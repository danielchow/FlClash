package core

import (
	"os"
	"path/filepath"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

type lifecycleTestTailscale struct {
	outbound.ProxyAdapter
	started atomic.Int32
	closed  atomic.Int32
	closedC chan struct{}
}

func newLifecycleTestTailscale(name string) *lifecycleTestTailscale {
	return &lifecycleTestTailscale{
		ProxyAdapter: outbound.NewRejectWithOption(outbound.RejectOption{Name: name}),
		closedC:      make(chan struct{}),
	}
}

func (l *lifecycleTestTailscale) StartReceiver() { l.started.Add(1) }
func (l *lifecycleTestTailscale) Close() error {
	if l.closed.Add(1) == 1 {
		close(l.closedC)
	}
	return nil
}

func TestTailscaleLifecycleApplyConfigAndShutdown(t *testing.T) {
	home := t.TempDir()
	previous := constant.Path.HomeDir()
	constant.SetHomeDir(home)
	t.Cleanup(func() {
		constant.SetHomeDir(previous)
		tunnel.UpdateProxies(nil, nil)
	})

	prev := newLifecycleTestTailscale("FLCLASH-TAILSCALE")
	wrappedPrev := outbound.NewAutoCloseProxyAdapter(prev)
	tunnel.UpdateProxies(map[string]constant.Proxy{
		"FLCLASH-TAILSCALE": adapter.NewProxy(wrappedPrev),
	}, nil)

	if err := os.WriteFile(filepath.Join(home, "config.yaml"), []byte("rules:\n  - MATCH,DIRECT\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := applyConfig(&SetupParams{}); err != nil {
		t.Fatalf("applyConfig = %v", err)
	}
	select {
	case <-prev.closedC:
	case <-time.After(3 * time.Second):
		t.Fatal("applyConfig did not close replaced Tailscale outbound")
	}

	active := newLifecycleTestTailscale("FLCLASH-TAILSCALE")
	wrappedActive := outbound.NewAutoCloseProxyAdapter(active)
	tunnel.UpdateProxies(map[string]constant.Proxy{
		"FLCLASH-TAILSCALE": adapter.NewProxy(wrappedActive),
	}, nil)
	startTailscaleReceivers()
	if active.started.Load() != 1 {
		t.Fatalf("StartReceiver ran %d times, want 1", active.started.Load())
	}

	handleShutdown()
	if active.closed.Load() != 1 {
		t.Fatalf("handleShutdown closed active Tailscale %d times, want 1", active.closed.Load())
	}
}
