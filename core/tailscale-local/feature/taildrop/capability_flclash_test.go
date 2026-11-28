package taildrop

import (
	"testing"

	"github.com/metacubex/tailscale/ipn/ipnlocal"
	"github.com/metacubex/tailscale/tailcfg"
	"github.com/metacubex/tailscale/types/logger"
)

type wireTestPeer struct {
	ipnlocal.PeerAPIHandler // unused methods must not be called by canPutFile
	node                    tailcfg.NodeView
	caps                    tailcfg.PeerCapMap
	sameUserUntagged        bool
}

func (h wireTestPeer) Peer() tailcfg.NodeView       { return h.node }
func (h wireTestPeer) PeerCaps() tailcfg.PeerCapMap { return h.caps }
func (h wireTestPeer) IsSelfUntagged() bool         { return h.sameUserUntagged }

func TestFlClashTaildropSenderAuthorization(t *testing.T) {
	for _, tc := range []struct {
		name               string
		sameUser, unsigned bool
		grant              string
		want               bool
	}{
		{"same untagged user", true, false, "", true},
		{"no sender grant", false, false, "", false},
		{"upstream sender grant", false, false, "https://tailscale.com/cap/file-send", true},
		{"incorrect fork sender grant", false, false, "https://github.com/metacubex/tailscale/cap/file-send", false},
		{"unsigned same user", true, true, "", false},
		{"unsigned explicit grant", false, true, "https://tailscale.com/cap/file-send", false},
	} {
		t.Run(tc.name, func(t *testing.T) {
			node := &tailcfg.Node{UnsignedPeerAPIOnly: tc.unsigned}
			h := wireTestPeer{node: node.View(), sameUserUntagged: tc.sameUser}
			if tc.grant != "" {
				h.caps = tailcfg.PeerCapMap{tailcfg.PeerCapability(tc.grant): nil}
			}
			if got := canPutFile(h); got != tc.want {
				t.Fatalf("canPutFile = %v, want %v", got, tc.want)
			}
		})
	}
}

func TestFlClashTaildropWireCapabilities(t *testing.T) {
	// These are protocol identifiers, not Go import paths. Keep the expected
	// strings independent of the fork's constants and its fake control server.
	for _, tc := range []struct{ got, want string }{
		{string(tailcfg.CapabilityFileSharing), "https://tailscale.com/cap/file-sharing"},
		{string(tailcfg.PeerCapabilityFileSharingTarget), "https://tailscale.com/cap/file-sharing-target"},
		{string(tailcfg.PeerCapabilityFileSharingSend), "https://tailscale.com/cap/file-send"},
	} {
		if tc.got != tc.want {
			t.Errorf("wire identifier = %q, want %q", tc.got, tc.want)
		}
	}
}

func TestFlClashTaildropControlCapability(t *testing.T) {
	e := &Extension{logf: logger.Discard}
	for _, tc := range []struct {
		name string
		caps tailcfg.NodeCapMap
		want bool
	}{
		{"real control grant", tailcfg.NodeCapMap{"https://tailscale.com/cap/file-sharing": nil}, true},
		{"revoked", nil, false},
		{"incorrect fork namespace", tailcfg.NodeCapMap{"https://github.com/metacubex/tailscale/cap/file-sharing": nil}, false},
	} {
		t.Run(tc.name, func(t *testing.T) {
			node := &tailcfg.Node{User: 1, CapMap: tc.caps}
			e.onSelfChange(node.View())
			if got := e.hasCapFileSharing(); got != tc.want {
				t.Fatalf("hasCapFileSharing = %v, want %v", got, tc.want)
			}
		})
	}
	e.onSelfChange(tailcfg.NodeView{})
	if e.hasCapFileSharing() {
		t.Fatal("invalid self node retained grant")
	}
}
