package tsnet_test

import (
	"context"
	"net"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	_ "github.com/metacubex/tailscale/feature/taildrop"
	"github.com/metacubex/tailscale/net/netmon"
	"github.com/metacubex/tailscale/tsnet"
	"github.com/metacubex/tailscale/types/logger"
	"github.com/metacubex/tailscale/util/eventbus"
)

func TestFlClashTsnetTaildropLocalAPIAndNetworkNotifyRace(t *testing.T) {
	control := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		http.Error(w, "offline test control", http.StatusServiceUnavailable)
	}))
	defer control.Close()

	srv := &tsnet.Server{
		Dir:        t.TempDir(),
		Hostname:   "flclash-test",
		ControlURL: control.URL,
		Logf:       logger.Discard,
	}
	if err := srv.Start(); err != nil {
		t.Fatalf("tsnet.Server.Start: %v", err)
	}

	lc, err := srv.LocalClient()
	if err != nil {
		srv.Close()
		t.Fatalf("LocalClient: %v", err)
	}

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	files, err := lc.WaitingFiles(ctx)
	// Before login, feature/taildrop's registered localapi handler responds with
	// ErrNoTaildrop ("Taildrop disabled; no storage directory") rather than 404
	// or "misconfigured taildrop extension".
	if err != nil {
		if !strings.Contains(err.Error(), "Taildrop disabled") {
			srv.Close()
			t.Fatalf("WaitingFiles via tsnet LocalAPI returned unexpected error: %v", err)
		}
	} else if len(files) != 0 {
		srv.Close()
		t.Fatalf("expected empty inbox, got %+v", files)
	}

	// Hammer NotifyNetworkChanged and InjectNetmonEvent concurrently with Close
	// to verify notifyMu drains cleanly before lb.Shutdown / magicsock.Close.
	var wg sync.WaitGroup
	stop := make(chan struct{})
	for i := 0; i < 4; i++ {
		wg.Add(1)
		go func(id int) {
			defer wg.Done()
			for {
				select {
				case <-stop:
					return
				default:
					if id%2 == 0 {
						srv.NotifyNetworkChanged("test-switch")
					} else {
						srv.InjectNetmonEvent()
					}
				}
			}
		}(i)
	}

	time.Sleep(150 * time.Millisecond)
	if err := srv.Close(); err != nil {
		close(stop)
		wg.Wait()
		t.Fatalf("Close: %v", err)
	}
	close(stop)
	wg.Wait()

	// Post-close notifications must be safe no-ops.
	srv.NotifyNetworkChanged("after-close")
	srv.InjectNetmonEvent()
}

func TestFlClashNetmonRefreshStateSyncAndStaticSafe(t *testing.T) {
	if netmon.NewStatic().RefreshState() {
		t.Fatal("NewStatic().RefreshState() unexpectedly returned true")
	}

	bus := eventbus.New()
	defer bus.Close()

	var currentIP atomic.Pointer[net.IPNet]
	ip1 := &net.IPNet{IP: net.ParseIP("192.0.2.10"), Mask: net.CIDRMask(24, 32)}
	ip2 := &net.IPNet{IP: net.ParseIP("198.51.100.20"), Mask: net.CIDRMask(24, 32)}
	currentIP.Store(ip1)

	netmon.RegisterInterfaceGetter(func() ([]netmon.Interface, error) {
		addr := currentIP.Load()
		return []netmon.Interface{{
			Interface: &net.Interface{
				Index: 1,
				MTU:   1500,
				Name:  "eth0",
				Flags: net.FlagUp | net.FlagRunning,
			},
			AltAddrs: []net.Addr{addr},
		}}, nil
	})
	t.Cleanup(func() { netmon.RegisterInterfaceGetter(nil) })

	mon, err := netmon.New(bus, logger.Discard)
	if err != nil {
		t.Fatalf("netmon.New: %v", err)
	}
	defer mon.Close()

	var cbCalls atomic.Int32
	mon.RegisterChangeCallback(func(*netmon.ChangeDelta) {
		cbCalls.Add(1)
	})
	mon.Start()

	// First RefreshState captures ip1 synchronously without waiting 1s debounce.
	mon.RefreshState()
	currentIP.Store(ip2)
	mon.RefreshState()

	st := mon.InterfaceState()
	found := false
	if st != nil {
		for _, pfxs := range st.InterfaceIPs {
			for _, pfx := range pfxs {
				if pfx.Addr().String() == "198.51.100.20" {
					found = true
				}
			}
		}
	}
	if !found {
		t.Fatalf("RefreshState did not synchronously update InterfaceState to ip2: %+v", st)
	}
	if cbCalls.Load() == 0 {
		t.Fatal("RefreshState did not invoke registered change callbacks")
	}
}
