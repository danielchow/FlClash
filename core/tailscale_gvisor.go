//go:build with_gvisor && !no_tailscale

package core

import "github.com/metacubex/mihomo/adapter/outbound"

func init() {
	registerTailscaleTunHook(outbound.MarkTailscaleTunStarted)
}
