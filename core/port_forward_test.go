package core

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"os"
	"path/filepath"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/tunnel"
)

func reserveFreeTCPPort(t *testing.T) int {
	t.Helper()
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	port := ln.Addr().(*net.TCPAddr).Port
	_ = ln.Close()
	return port
}

func startTCPEchoServer(t *testing.T, prefix string) (string, int) {
	t.Helper()
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = ln.Close() })
	go func() {
		for {
			c, err := ln.Accept()
			if err != nil {
				return
			}
			go func(conn net.Conn) {
				defer conn.Close()
				buf := make([]byte, 1024)
				n, err := conn.Read(buf)
				if err != nil && err != io.EOF {
					return
				}
				_, _ = conn.Write([]byte(prefix + string(buf[:n])))
			}(c)
		}
	}()
	addr := ln.Addr().(*net.TCPAddr)
	return addr.IP.String(), addr.Port
}

func startUDPEchoServer(t *testing.T, prefix string) (string, int) {
	t.Helper()
	pc, err := net.ListenPacket("udp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = pc.Close() })
	go func() {
		buf := make([]byte, 2048)
		for {
			n, addr, err := pc.ReadFrom(buf)
			if err != nil {
				return
			}
			_, _ = pc.WriteTo([]byte(prefix+string(buf[:n])), addr)
		}
	}()
	addr := pc.LocalAddr().(*net.UDPAddr)
	return addr.IP.String(), addr.Port
}

func setupDirectTunnelEnv(t *testing.T) {
	t.Helper()
	keepTunnel(t)
	previousRunning := isRunning.Load()
	tunnel.UpdateProxies(map[string]C.Proxy{
		"DIRECT": adapter.NewProxy(outbound.NewDirect()),
	}, nil)
	tunnel.OnRunning()
	managedPortForwards.resetForTest()
	isRunning.Store(true)
	t.Cleanup(func() {
		isRunning.Store(false)
		managedPortForwards.reconcile(false)
		managedPortForwards.resetForTest()
		isRunning.Store(previousRunning)
	})
}

func (m *portForwardManager) resetForTest() {
	m.mu.Lock()
	for id, active := range m.active {
		active.close()
		delete(m.active, id)
	}
	m.desired = nil
	m.profileTunnels = nil
	m.statuses = map[string]PortForwardStatus{}
	m.lastSyncSeq = 0
	m.mu.Unlock()
	m.connsMu.Lock()
	m.totalConns = map[string]*atomic.Int64{}
	m.connsMu.Unlock()
}

type staticProxyProvider struct {
	provider.ProxyProvider
	name    string
	proxies []C.Proxy
}

func (p *staticProxyProvider) Name() string                      { return p.name }
func (p *staticProxyProvider) VehicleType() provider.VehicleType { return provider.Compatible }
func (p *staticProxyProvider) Type() provider.ProviderType       { return provider.Proxy }
func (p *staticProxyProvider) Initial() error                    { return nil }
func (p *staticProxyProvider) Update() error                     { return nil }
func (p *staticProxyProvider) Proxies() []C.Proxy                { return p.proxies }
func (p *staticProxyProvider) Count() int                        { return len(p.proxies) }
func (p *staticProxyProvider) Touch()                            {}
func (p *staticProxyProvider) HealthCheck()                      {}
func (p *staticProxyProvider) Version() uint32                   { return 1 }
func (p *staticProxyProvider) HealthCheckURL() string            { return "" }
func (p *staticProxyProvider) MarshalJSON() ([]byte, error) {
	return json.Marshal(map[string]string{"name": p.name})
}

func TestPortForwardTCPAndUDPEchoAndMetrics(t *testing.T) {
	setupDirectTunnelEnv(t)

	tcpHost, tcpTargetPort := startTCPEchoServer(t, "tcp:")
	udpHost, udpTargetPort := startUDPEchoServer(t, "udp:")
	tcpListenPort := reserveFreeTCPPort(t)
	udpListenPort := reserveFreeTCPPort(t)

	snap := handleSyncPortForwards(PortForwardSyncParams{
		Rules: []PortForwardRule{
			{
				ID:         "r-tcp",
				Name:       "TCP Echo",
				Enable:     true,
				Network:    "tcp",
				ListenHost: "127.0.0.1",
				ListenPort: tcpListenPort,
				TargetHost: tcpHost,
				TargetPort: tcpTargetPort,
				Proxy:      "DIRECT",
			},
			{
				ID:         "r-udp",
				Name:       "UDP Echo",
				Enable:     true,
				Network:    "udp",
				ListenHost: "127.0.0.1",
				ListenPort: udpListenPort,
				TargetHost: udpHost,
				TargetPort: udpTargetPort,
				Proxy:      "DIRECT",
			},
		},
	}, 1)
	if len(snap.Managed) != 2 || snap.Managed[0].State != "listening" || snap.Managed[1].State != "listening" {
		t.Fatalf("unexpected statuses: %+v", snap.Managed)
	}

	conn, err := net.DialTimeout("tcp", fmt.Sprintf("127.0.0.1:%d", tcpListenPort), 2*time.Second)
	if err != nil {
		t.Fatalf("dial tcp forward: %v", err)
	}
	_ = conn.SetDeadline(time.Now().Add(2 * time.Second))
	if _, err := conn.Write([]byte("ping")); err != nil {
		t.Fatal(err)
	}
	resp, err := io.ReadAll(conn)
	_ = conn.Close()
	if err != nil {
		t.Fatal(err)
	}
	if string(resp) != "tcp:ping" {
		t.Fatalf("tcp echo = %q, want tcp:ping", string(resp))
	}

	uconn, err := net.DialTimeout("udp", fmt.Sprintf("127.0.0.1:%d", udpListenPort), 2*time.Second)
	if err != nil {
		t.Fatalf("dial udp forward: %v", err)
	}
	_ = uconn.SetDeadline(time.Now().Add(2 * time.Second))
	if _, err := uconn.Write([]byte("hello")); err != nil {
		t.Fatal(err)
	}
	buf := make([]byte, 64)
	n, err := uconn.Read(buf)
	_ = uconn.Close()
	if err != nil {
		t.Fatalf("udp read: %v", err)
	}
	if string(buf[:n]) != "udp:hello" {
		t.Fatalf("udp echo = %q, want udp:hello", string(buf[:n]))
	}

	deadline := time.Now().Add(2 * time.Second)
	for time.Now().Before(deadline) {
		status := handleGetPortForwardStatus()
		if len(status.Managed) == 2 &&
			status.Managed[0].TotalConnections >= 1 &&
			status.Managed[1].TotalConnections >= 1 {
			return
		}
		time.Sleep(25 * time.Millisecond)
	}
	t.Fatalf("expected TCP and UDP total-connections >= 1, got %+v", handleGetPortForwardStatus().Managed)
}

func TestPortForwardHotEditAndStopReleasesSocket(t *testing.T) {
	setupDirectTunnelEnv(t)

	host1, port1 := startTCPEchoServer(t, "one:")
	host2, port2 := startTCPEchoServer(t, "two:")
	listenPort := reserveFreeTCPPort(t)

	_ = handleSyncPortForwards(PortForwardSyncParams{
		Rules: []PortForwardRule{{
			ID: "r1", Enable: true, Network: "tcp",
			ListenHost: "127.0.0.1", ListenPort: listenPort,
			TargetHost: host1, TargetPort: port1, Proxy: "DIRECT",
		}},
	}, 1)

	snap := handleSyncPortForwards(PortForwardSyncParams{
		Rules: []PortForwardRule{{
			ID: "r1", Enable: true, Network: "tcp",
			ListenHost: "127.0.0.1", ListenPort: listenPort,
			TargetHost: host2, TargetPort: port2, Proxy: "DIRECT",
		}},
	}, 2)
	if snap.Managed[0].State != "listening" {
		t.Fatalf("hot edit failed: %+v", snap.Managed[0])
	}

	conn, err := net.DialTimeout("tcp", fmt.Sprintf("127.0.0.1:%d", listenPort), 2*time.Second)
	if err != nil {
		t.Fatal(err)
	}
	_ = conn.SetDeadline(time.Now().Add(2 * time.Second))
	_, _ = conn.Write([]byte("ok"))
	got, _ := io.ReadAll(conn)
	_ = conn.Close()
	if string(got) != "two:ok" {
		t.Fatalf("after hot edit got %q, want two:ok", string(got))
	}

	isRunning.Store(false)
	managedPortForwards.reconcile(false)

	ln, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", listenPort))
	if err != nil {
		t.Fatalf("listen port not released after stop: %v", err)
	}
	_ = ln.Close()
}

func TestPortForwardDualStackRollbackConflictsAndValidation(t *testing.T) {
	setupDirectTunnelEnv(t)

	occupiedUDP, err := net.ListenPacket("udp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer occupiedUDP.Close()
	busyPort := occupiedUDP.LocalAddr().(*net.UDPAddr).Port

	freePort := reserveFreeTCPPort(t)
	snap := handleSyncPortForwards(PortForwardSyncParams{
		Rules: []PortForwardRule{
			{
				ID: "dual-fail", Enable: true, Network: "tcp+udp",
				ListenHost: "127.0.0.1", ListenPort: busyPort,
				TargetHost: "127.0.0.1", TargetPort: 80, Proxy: "DIRECT",
			},
			{
				ID: "ok-dual", Enable: true, Network: "tcp+udp",
				ListenHost: "127.0.0.1", ListenPort: freePort,
				TargetHost: "127.0.0.1", TargetPort: 80, Proxy: "DIRECT",
			},
			{
				ID: "conflict-tcp", Enable: true, Network: "tcp",
				ListenHost: "127.0.0.1", ListenPort: freePort,
				TargetHost: "127.0.0.1", TargetPort: 81, Proxy: "DIRECT",
			},
			{
				ID: "bad-target", Enable: true, Network: "tcp",
				ListenHost: "127.0.0.1", ListenPort: reserveFreeTCPPort(t),
				TargetHost: "bad host", TargetPort: 80, Proxy: "DIRECT",
			},
		},
	}, 1)
	byID := map[string]PortForwardStatus{}
	for _, s := range snap.Managed {
		byID[s.ID] = s
	}

	if byID["dual-fail"].State != "error" {
		t.Fatalf("dual-fail state = %+v, want error", byID["dual-fail"])
	}
	ln, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", busyPort))
	if err != nil {
		t.Fatalf("TCP socket leaked after UDP bind failure: %v", err)
	}
	_ = ln.Close()

	if byID["ok-dual"].State != "listening" {
		t.Fatalf("ok-dual state = %+v, want listening", byID["ok-dual"])
	}
	if byID["conflict-tcp"].State != "error" || !strings.Contains(byID["conflict-tcp"].Error, "already used") {
		t.Fatalf("conflict-tcp state = %+v, want conflict error", byID["conflict-tcp"])
	}
	if byID["bad-target"].State != "error" {
		t.Fatalf("bad-target state = %+v, want error", byID["bad-target"])
	}
}

func TestPortForwardProviderLeafProxySlashNameAndReconcileRecovery(t *testing.T) {
	setupDirectTunnelEnv(t)

	host, targetPort := startTCPEchoServer(t, "leaf:")
	listenPort := reserveFreeTCPPort(t)
	slashProxyName := "HK / 01"

	snap := handleSyncPortForwards(PortForwardSyncParams{
		Rules: []PortForwardRule{{
			ID: "r-prov", Enable: true, Network: "tcp",
			ListenHost: "127.0.0.1", ListenPort: listenPort,
			TargetHost: host, TargetPort: targetPort, Proxy: slashProxyName,
		}},
	}, 1)
	if snap.Managed[0].State != "error" {
		t.Fatalf("expected missing proxy error, got %+v", snap.Managed[0])
	}

	namedAdapter := &namedDirectAdapter{
		ProxyAdapter: outbound.NewDirect(),
		name:         slashProxyName,
	}
	namedLeaf := adapter.NewProxy(namedAdapter)
	tunnel.UpdateProxies(
		map[string]C.Proxy{"DIRECT": adapter.NewProxy(outbound.NewDirect())},
		map[string]provider.ProxyProvider{
			"prov-a": &staticProxyProvider{name: "prov-a", proxies: []C.Proxy{namedLeaf}},
		},
	)
	reconcileManagedTunnelsIfRunning()

	recovered := handleGetPortForwardStatus()
	if recovered.Managed[0].State != "listening" {
		t.Fatalf("expected auto-recovery after provider update, got %+v", recovered.Managed[0])
	}

	conn, err := net.DialTimeout("tcp", fmt.Sprintf("127.0.0.1:%d", listenPort), 2*time.Second)
	if err != nil {
		t.Fatal(err)
	}
	_ = conn.SetDeadline(time.Now().Add(2 * time.Second))
	_, _ = conn.Write([]byte("hi"))
	got, _ := io.ReadAll(conn)
	_ = conn.Close()
	if string(got) != "leaf:hi" {
		t.Fatalf("provider leaf forward got %q, want leaf:hi", string(got))
	}

	testRes, err := handleTestPortForward(PortForwardTestParams{
		TargetHost: host, TargetPort: targetPort, Proxy: slashProxyName, TimeoutMs: 2000,
	})
	if err != nil || !testRes.OK || testRes.ResolvedProxy != slashProxyName {
		t.Fatalf("handleTestPortForward = %+v, err=%v", testRes, err)
	}
	if namedAdapter.dials.Load() < 2 {
		t.Fatalf("provider leaf adapter dials = %d, want >= 2", namedAdapter.dials.Load())
	}

	closedPort := reserveFreeTCPPort(t)
	failRes, err := handleTestPortForward(PortForwardTestParams{
		TargetHost: "127.0.0.1", TargetPort: closedPort, Proxy: "DIRECT", TimeoutMs: 1000,
	})
	if err != nil || failRes.OK || failRes.Error == "" {
		t.Fatalf("expected reachability failure, got %+v, err=%v", failRes, err)
	}
}

type namedDirectAdapter struct {
	C.ProxyAdapter
	name  string
	dials atomic.Int32
}

func (n *namedDirectAdapter) Name() string { return n.name }

func (n *namedDirectAdapter) DialContext(ctx context.Context, metadata *C.Metadata) (C.Conn, error) {
	n.dials.Add(1)
	raw, err := (&net.Dialer{}).DialContext(ctx, "tcp", metadata.RemoteAddress())
	if err != nil {
		return nil, err
	}
	return outbound.NewConn(raw, n), nil
}

func TestPortForwardLatestIntentSeqAndStoppedYAMLTunnels(t *testing.T) {
	setupDirectTunnelEnv(t)

	portA := reserveFreeTCPPort(t)
	portB := reserveFreeTCPPort(t)

	_ = handleSyncPortForwards(PortForwardSyncParams{
		Rules: []PortForwardRule{{
			ID: "newer", Enable: true, Network: "tcp",
			ListenHost: "127.0.0.1", ListenPort: portB,
			TargetHost: "127.0.0.1", TargetPort: 80, Proxy: "DIRECT",
		}},
	}, 20)
	_ = handleSyncPortForwards(PortForwardSyncParams{
		Rules: []PortForwardRule{{
			ID: "stale", Enable: true, Network: "tcp",
			ListenHost: "127.0.0.1", ListenPort: portA,
			TargetHost: "127.0.0.1", TargetPort: 80, Proxy: "DIRECT",
		}},
	}, 10)
	snap := handleGetPortForwardStatus()
	if len(snap.Managed) != 1 || snap.Managed[0].ID != "newer" {
		t.Fatalf("stale seq overwrote newer rules: %+v", snap.Managed)
	}

	home := t.TempDir()
	prevHome := C.Path.HomeDir()
	C.SetHomeDir(home)
	t.Cleanup(func() { C.SetHomeDir(prevHome) })

	yamlPort := reserveFreeTCPPort(t)
	cfg := fmt.Sprintf("tunnels:\n  - tcp,127.0.0.1:%d,127.0.0.1:80,DIRECT\n", yamlPort)
	if err := os.WriteFile(filepath.Join(home, "config.yaml"), []byte(cfg), 0o600); err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() {
		tunnel.UpdateRules(nil, nil, nil)
	})

	isRunning.Store(false)
	if err := applyConfig(&SetupParams{}); err != nil {
		t.Fatalf("applyConfig = %v", err)
	}

	ln, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", yamlPort))
	if err != nil {
		t.Fatalf("YAML tunnel bound while core was stopped: %v", err)
	}
	_ = ln.Close()

	stoppedSnap := handleGetPortForwardStatus()
	if len(stoppedSnap.ProfileTunnels) != 1 {
		t.Fatalf("profile tunnels = %+v, want 1", stoppedSnap.ProfileTunnels)
	}
}
