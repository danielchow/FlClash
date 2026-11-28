package core

import (
	"sync"

	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

type underlyingAdapter interface {
	UnderlyingAdapter() constant.ProxyAdapter
}

type tailscaleReceiver interface {
	StartReceiver()
}

type tailscaleNetworkNotifier interface {
	NotifyNetworkChanged(reason string)
	InjectNetmonEvent()
}

var (
	tailscaleTunHookMu    sync.RWMutex
	onTailscaleTunStarted func()
)

func registerTailscaleTunHook(fn func()) {
	tailscaleTunHookMu.Lock()
	onTailscaleTunStarted = fn
	tailscaleTunHookMu.Unlock()
}

func markTailscaleTunStarted() {
	tailscaleTunHookMu.RLock()
	fn := onTailscaleTunStarted
	tailscaleTunHookMu.RUnlock()
	if fn != nil {
		fn()
	}
}

func unwrapAdapter(a constant.ProxyAdapter) constant.ProxyAdapter {
	for {
		u, ok := a.(underlyingAdapter)
		if !ok {
			return a
		}
		next := u.UnderlyingAdapter()
		if next == nil || next == a {
			return a
		}
		a = next
	}
}

func visitUnwrappedAdapters(visit func(adapter constant.ProxyAdapter)) {
	seen := make(map[constant.ProxyAdapter]struct{})
	handle := func(proxy constant.Proxy) {
		if proxy == nil {
			return
		}
		adapter := unwrapAdapter(proxy.Adapter())
		if adapter == nil {
			return
		}
		if _, done := seen[adapter]; done {
			return
		}
		seen[adapter] = struct{}{}
		visit(adapter)
	}
	for _, proxy := range tunnel.AllProxies() {
		handle(proxy)
	}
	for _, provider := range tunnel.ProvidersSnapshot() {
		for _, proxy := range provider.Proxies() {
			handle(proxy)
		}
	}
}

func snapshotManagedTailscaleOutbounds() map[constant.ProxyAdapter]struct{} {
	out := make(map[constant.ProxyAdapter]struct{})
	visitUnwrappedAdapters(func(adapter constant.ProxyAdapter) {
		_, isReceiver := adapter.(tailscaleReceiver)
		_, isNotifier := adapter.(tailscaleNetworkNotifier)
		if isReceiver || isNotifier {
			out[adapter] = struct{}{}
		}
	})
	return out
}

func closeReplacedTailscaleOutbounds(prev, current map[constant.ProxyAdapter]struct{}) {
	for adapter := range prev {
		if _, kept := current[adapter]; kept {
			continue
		}
		_ = adapter.Close()
	}
}

func startTailscaleReceivers() {
	visitUnwrappedAdapters(func(adapter constant.ProxyAdapter) {
		if receiver, ok := adapter.(tailscaleReceiver); ok {
			receiver.StartReceiver()
		}
	})
}

func notifyTailscaleNetworkChanged(reason string) {
	visitUnwrappedAdapters(func(adapter constant.ProxyAdapter) {
		if notifier, ok := adapter.(tailscaleNetworkNotifier); ok {
			notifier.NotifyNetworkChanged(reason)
		}
	})
}

func injectTailscaleNetmonEvent() {
	visitUnwrappedAdapters(func(adapter constant.ProxyAdapter) {
		if notifier, ok := adapter.(tailscaleNetworkNotifier); ok {
			notifier.InjectNetmonEvent()
		}
	})
}
