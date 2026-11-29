//go:build with_gvisor && !no_tailscale

package core

import "github.com/metacubex/mihomo/adapter/outbound"

func init() {
	registerTailscaleTunHook(outbound.MarkTailscaleTunStarted)
	outbound.SetTaildropExportNotify(func(ev outbound.TaildropExportEvent) {
		onTaildropExport(ev.ProxyName, ev.FileName, ev.Path, ev.Size, ev.Err)
	})
}
