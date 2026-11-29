package core

import (
	"context"
	"fmt"
	"net"
	"net/netip"
	"strconv"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/adapter/inbound"
	C "github.com/metacubex/mihomo/constant"
	LC "github.com/metacubex/mihomo/listener/config"
	LT "github.com/metacubex/mihomo/listener/tunnel"
	"github.com/metacubex/mihomo/transport/socks5"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

const (
	pfInboundPrefix      = "pf:"
	pfTestDefaultTimeout = 5000
	pfTestMinTimeout     = 500
	pfTestMaxTimeout     = 15000
	pfDefaultListenHost  = "127.0.0.1"
)

type tunnelSpec struct {
	tcp        bool
	udp        bool
	listenAddr string
	targetAddr string
	proxy      string
}

type managedTunnel struct {
	spec        tunnelSpec
	tcpListener *LT.Listener
	udpListener *LT.PacketConn
	boundAddr   string
}

func (m *managedTunnel) close() {
	if m.tcpListener != nil {
		_ = m.tcpListener.Close()
		m.tcpListener = nil
	}
	if m.udpListener != nil {
		_ = m.udpListener.Close()
		m.udpListener = nil
	}
}

type portForwardManager struct {
	mu             sync.Mutex
	lastSyncSeq    uint64
	desired        []PortForwardRule
	profileTunnels []ProfileTunnelInfo
	active         map[string]*managedTunnel
	statuses       map[string]PortForwardStatus
	totalConns     map[string]*atomic.Int64
	connsMu        sync.RWMutex
}

var managedPortForwards = &portForwardManager{
	active:     map[string]*managedTunnel{},
	statuses:   map[string]PortForwardStatus{},
	totalConns: map[string]*atomic.Int64{},
}

func pfInboundName(id string) string {
	return pfInboundPrefix + id
}

func observePortForwardTracker(tracker statistic.Tracker) {
	if tracker == nil {
		return
	}
	info := tracker.Info()
	if info == nil || info.Metadata == nil {
		return
	}
	inName := info.Metadata.InName
	if !strings.HasPrefix(inName, pfInboundPrefix) {
		return
	}
	id := strings.TrimPrefix(inName, pfInboundPrefix)
	managedPortForwards.incTotalConn(id)
}

func (m *portForwardManager) incTotalConn(id string) {
	m.connsMu.RLock()
	counter := m.totalConns[id]
	m.connsMu.RUnlock()
	if counter != nil {
		counter.Add(1)
		return
	}
	m.connsMu.Lock()
	counter = m.totalConns[id]
	if counter == nil {
		counter = &atomic.Int64{}
		m.totalConns[id] = counter
	}
	m.connsMu.Unlock()
	counter.Add(1)
}

func (m *portForwardManager) totalConnCount(id string) int64 {
	m.connsMu.RLock()
	counter := m.totalConns[id]
	m.connsMu.RUnlock()
	if counter == nil {
		return 0
	}
	return counter.Load()
}

func (m *portForwardManager) pruneCountersLocked(keep map[string]struct{}) {
	m.connsMu.Lock()
	for id := range m.totalConns {
		if _, ok := keep[id]; !ok {
			delete(m.totalConns, id)
		}
	}
	m.connsMu.Unlock()
}

func stripBrackets(host string) string {
	trimmed := strings.TrimSpace(host)
	if strings.HasPrefix(trimmed, "[") && strings.HasSuffix(trimmed, "]") {
		return trimmed[1 : len(trimmed)-1]
	}
	return trimmed
}

func parsePortForwardSpec(rule PortForwardRule) (tunnelSpec, error) {
	if strings.TrimSpace(rule.ID) == "" {
		return tunnelSpec{}, fmt.Errorf("rule id is required")
	}
	if rule.ListenPort < 1 || rule.ListenPort > 65535 {
		return tunnelSpec{}, fmt.Errorf("invalid listen port: %d", rule.ListenPort)
	}
	if rule.TargetPort < 1 || rule.TargetPort > 65535 {
		return tunnelSpec{}, fmt.Errorf("invalid target port: %d", rule.TargetPort)
	}

	var spec tunnelSpec
	switch strings.ToLower(strings.TrimSpace(rule.Network)) {
	case "", "tcp":
		spec.tcp = true
	case "udp":
		spec.udp = true
	case "tcp+udp", "tcp/udp", "udp/tcp":
		spec.tcp = true
		spec.udp = true
	default:
		return tunnelSpec{}, fmt.Errorf("invalid network: %s", rule.Network)
	}

	listenHost := stripBrackets(rule.ListenHost)
	if listenHost == "" {
		listenHost = pfDefaultListenHost
	}
	listenIP, err := netip.ParseAddr(listenHost)
	if err != nil || listenIP.Zone() != "" {
		return tunnelSpec{}, fmt.Errorf("invalid listen host: %s", rule.ListenHost)
	}
	spec.listenAddr = net.JoinHostPort(listenIP.String(), strconv.Itoa(rule.ListenPort))

	targetHost := stripBrackets(rule.TargetHost)
	if targetHost == "" || strings.ContainsAny(targetHost, " \t\r\n%") {
		return tunnelSpec{}, fmt.Errorf("invalid target host: %s", rule.TargetHost)
	}
	for _, r := range targetHost {
		if r < 0x20 || r == 0x7f {
			return tunnelSpec{}, fmt.Errorf("invalid target host: %s", rule.TargetHost)
		}
	}
	targetAddr := net.JoinHostPort(targetHost, strconv.Itoa(rule.TargetPort))
	// Pre-validate before LT.New/LT.NewUDP, which bind the OS socket before parsing target.
	if socks5.ParseAddr(targetAddr) == nil {
		return tunnelSpec{}, fmt.Errorf("invalid target address: %s", targetAddr)
	}
	spec.targetAddr = targetAddr
	spec.proxy = strings.TrimSpace(rule.Proxy)
	return spec, nil
}

func (m *portForwardManager) setProfileTunnels(tunnels []LC.Tunnel) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if len(tunnels) == 0 {
		m.profileTunnels = []ProfileTunnelInfo{}
		return
	}
	out := make([]ProfileTunnelInfo, 0, len(tunnels))
	for _, t := range tunnels {
		nets := append([]string(nil), t.Network...)
		if nets == nil {
			nets = []string{}
		}
		out = append(out, ProfileTunnelInfo{
			Network: nets,
			Address: t.Address,
			Target:  t.Target,
			Proxy:   t.Proxy,
		})
	}
	m.profileTunnels = out
}

func (m *portForwardManager) setDesiredIfLatest(rules []PortForwardRule, seq uint64) bool {
	m.mu.Lock()
	defer m.mu.Unlock()
	if seq != 0 && seq < m.lastSyncSeq {
		return false
	}
	if seq != 0 {
		m.lastSyncSeq = seq
	}
	copied := make([]PortForwardRule, len(rules))
	copy(copied, rules)
	m.desired = copied
	return true
}

func (m *portForwardManager) reconcile(running bool) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.reconcileLocked(running)
}

func (m *portForwardManager) reconcileLocked(running bool) {
	keepIDs := make(map[string]struct{}, len(m.desired))
	for _, rule := range m.desired {
		keepIDs[rule.ID] = struct{}{}
	}
	m.pruneCountersLocked(keepIDs)

	if !running {
		for id, active := range m.active {
			active.close()
			delete(m.active, id)
		}
		nextStatuses := make(map[string]PortForwardStatus, len(m.desired))
		for _, rule := range m.desired {
			state := "disabled"
			if rule.Enable {
				state = "stopped"
			}
			nextStatuses[rule.ID] = PortForwardStatus{ID: rule.ID, State: state}
		}
		m.statuses = nextStatuses
		return
	}

	type bindKey struct {
		proto string
		addr  string
	}
	claimed := map[bindKey]string{}
	specs := make(map[string]tunnelSpec, len(m.desired))
	nextStatuses := make(map[string]PortForwardStatus, len(m.desired))

	for _, rule := range m.desired {
		if !rule.Enable {
			nextStatuses[rule.ID] = PortForwardStatus{ID: rule.ID, State: "disabled"}
			continue
		}
		spec, err := parsePortForwardSpec(rule)
		if err != nil {
			nextStatuses[rule.ID] = PortForwardStatus{ID: rule.ID, State: "error", Error: err.Error()}
			continue
		}
		conflict := ""
		if spec.tcp {
			if owner, ok := claimed[bindKey{proto: "tcp", addr: spec.listenAddr}]; ok {
				conflict = owner
			}
		}
		if conflict == "" && spec.udp {
			if owner, ok := claimed[bindKey{proto: "udp", addr: spec.listenAddr}]; ok {
				conflict = owner
			}
		}
		if conflict != "" {
			nextStatuses[rule.ID] = PortForwardStatus{
				ID:    rule.ID,
				State: "error",
				Error: fmt.Sprintf("listen address %s already used by another rule", spec.listenAddr),
			}
			continue
		}
		if spec.tcp {
			claimed[bindKey{proto: "tcp", addr: spec.listenAddr}] = rule.ID
		}
		if spec.udp {
			claimed[bindKey{proto: "udp", addr: spec.listenAddr}] = rule.ID
		}
		specs[rule.ID] = spec
	}

	// Close removed, disabled, invalidated, or changed listeners before binding new ones.
	for id, active := range m.active {
		want, ok := specs[id]
		if !ok || active.spec != want {
			active.close()
			delete(m.active, id)
		}
	}

	lc := inbound.NewListenConfig()
	for _, rule := range m.desired {
		spec, ok := specs[rule.ID]
		if !ok {
			continue
		}
		if spec.proxy != "" && lookupProxy(spec.proxy) == nil {
			if active, exists := m.active[rule.ID]; exists {
				active.close()
				delete(m.active, rule.ID)
			}
			nextStatuses[rule.ID] = PortForwardStatus{
				ID:    rule.ID,
				State: "error",
				Error: fmt.Sprintf("proxy %q not found", spec.proxy),
			}
			continue
		}
		if active, exists := m.active[rule.ID]; exists {
			nextStatuses[rule.ID] = PortForwardStatus{
				ID:           rule.ID,
				State:        "listening",
				BoundAddress: active.boundAddr,
			}
			continue
		}

		additions := []inbound.Addition{inbound.WithInName(pfInboundName(rule.ID))}
		mt := &managedTunnel{spec: spec}
		var bindErr error
		if spec.tcp {
			l, err := LT.New(spec.listenAddr, spec.targetAddr, spec.proxy, lc, tunnel.Tunnel, additions...)
			if err != nil {
				bindErr = err
			} else {
				mt.tcpListener = l
				mt.boundAddr = l.Address()
			}
		}
		if bindErr == nil && spec.udp {
			l, err := LT.NewUDP(spec.listenAddr, spec.targetAddr, spec.proxy, lc, tunnel.Tunnel, additions...)
			if err != nil {
				bindErr = err
			} else {
				mt.udpListener = l
				if mt.boundAddr == "" {
					mt.boundAddr = l.Address()
				}
			}
		}
		if bindErr != nil {
			mt.close()
			nextStatuses[rule.ID] = PortForwardStatus{
				ID:    rule.ID,
				State: "error",
				Error: bindErr.Error(),
			}
			continue
		}
		m.active[rule.ID] = mt
		nextStatuses[rule.ID] = PortForwardStatus{
			ID:           rule.ID,
			State:        "listening",
			BoundAddress: mt.boundAddr,
		}
	}

	m.statuses = nextStatuses
}

func (m *portForwardManager) snapshot(running bool) PortForwardSnapshot {
	type liveStats struct {
		active   int
		upload   int64
		download int64
	}
	statsByID := map[string]*liveStats{}
	statistic.DefaultManager.Range(func(t statistic.Tracker) bool {
		info := t.Info()
		if info == nil || info.Metadata == nil {
			return true
		}
		inName := info.Metadata.InName
		if !strings.HasPrefix(inName, pfInboundPrefix) {
			return true
		}
		id := strings.TrimPrefix(inName, pfInboundPrefix)
		st := statsByID[id]
		if st == nil {
			st = &liveStats{}
			statsByID[id] = st
		}
		st.active++
		st.upload += info.UploadTotal.Load()
		st.download += info.DownloadTotal.Load()
		return true
	})

	m.mu.Lock()
	defer m.mu.Unlock()
	managed := make([]PortForwardStatus, 0, len(m.desired))
	for _, rule := range m.desired {
		st, ok := m.statuses[rule.ID]
		if !ok {
			state := "disabled"
			if rule.Enable {
				state = "stopped"
			}
			st = PortForwardStatus{ID: rule.ID, State: state}
		}
		st.TotalConnections = m.totalConnCount(rule.ID)
		if live := statsByID[rule.ID]; live != nil {
			st.ActiveConnections = live.active
			st.Upload = live.upload
			st.Download = live.download
		}
		managed = append(managed, st)
	}
	profile := make([]ProfileTunnelInfo, len(m.profileTunnels))
	copy(profile, m.profileTunnels)
	return PortForwardSnapshot{
		Managed:        managed,
		ProfileTunnels: profile,
		Running:        running,
	}
}

func reconcileManagedTunnels(running bool) {
	managedPortForwards.reconcile(running)
}

func reconcileManagedTunnelsIfRunning() {
	configMu.Lock()
	defer configMu.Unlock()
	if isRunning.Load() {
		managedPortForwards.reconcile(true)
	}
}

func handleSyncPortForwards(params PortForwardSyncParams, seq uint64) PortForwardSnapshot {
	configMu.Lock()
	defer configMu.Unlock()
	if managedPortForwards.setDesiredIfLatest(params.Rules, seq) {
		managedPortForwards.reconcile(isRunning.Load())
	}
	return managedPortForwards.snapshot(isRunning.Load())
}

func handleGetPortForwardStatus() PortForwardSnapshot {
	return managedPortForwards.snapshot(isRunning.Load())
}

func handleTestPortForward(params PortForwardTestParams) (*PortForwardTestResult, error) {
	host := stripBrackets(params.TargetHost)
	if host == "" || strings.ContainsAny(host, " \t\r\n%") {
		return nil, &MethodError{Code: "invalid_arguments", Message: fmt.Sprintf("invalid target host: %s", params.TargetHost)}
	}
	for _, r := range host {
		if r < 0x20 || r == 0x7f {
			return nil, &MethodError{Code: "invalid_arguments", Message: fmt.Sprintf("invalid target host: %s", params.TargetHost)}
		}
	}
	if params.TargetPort < 1 || params.TargetPort > 65535 {
		return nil, &MethodError{Code: "invalid_arguments", Message: fmt.Sprintf("invalid target port: %d", params.TargetPort)}
	}

	metadata := &C.Metadata{
		NetWork: C.TCP,
		Type:    C.INNER,
		DstPort: uint16(params.TargetPort),
	}
	if ip, err := netip.ParseAddr(host); err == nil {
		metadata.DstIP = ip
	} else {
		metadata.Host = host
	}

	proxyName := strings.TrimSpace(params.Proxy)
	var proxy C.Proxy
	if proxyName != "" {
		proxy = lookupProxy(proxyName)
		if proxy == nil {
			return &PortForwardTestResult{
				OK:    false,
				Error: fmt.Sprintf("proxy %q not found", proxyName),
			}, nil
		}
	} else {
		resolved, err := tunnel.ResolveRoute(metadata)
		if err != nil {
			return &PortForwardTestResult{
				OK:    false,
				Error: err.Error(),
			}, nil
		}
		proxy = resolved
	}

	timeout := clampTimeoutMs(params.TimeoutMs, pfTestDefaultTimeout, pfTestMinTimeout, pfTestMaxTimeout)
	ctx, cancel := context.WithTimeout(context.Background(), timeout)
	defer cancel()

	start := time.Now()
	conn, err := proxy.DialContext(ctx, metadata)
	if err != nil {
		return &PortForwardTestResult{
			OK:            false,
			ResolvedProxy: proxy.Name(),
			Error:         err.Error(),
		}, nil
	}
	latencyMs := float64(time.Since(start).Microseconds()) / 1000.0
	resolved := proxy.Name()
	if chains := conn.Chains(); len(chains) > 0 {
		resolved = chains.String()
	}
	_ = conn.Close()
	return &PortForwardTestResult{
		OK:            true,
		LatencyMs:     latencyMs,
		ResolvedProxy: resolved,
	}, nil
}
