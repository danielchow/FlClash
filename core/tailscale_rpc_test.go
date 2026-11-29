package core

import (
	"context"
	"errors"
	"io"
	"net/netip"
	"os"
	"path/filepath"
	"sync"
	"testing"

	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/tailscale/client/tailscale/apitype"
	"github.com/metacubex/tailscale/ipn"
	"github.com/metacubex/tailscale/ipn/ipnstate"
	"github.com/metacubex/tailscale/tailcfg"
	"github.com/metacubex/tailscale/types/key"
)

type fakeTailscaleClient struct {
	mu                sync.Mutex
	status            *ipnstate.Status
	statusErr         error
	fileTargets       []apitype.FileTarget
	fileTargetsErr    error
	pingRes           *ipnstate.PingResult
	pingErr           error
	pushFn            func(ctx context.Context, target tailcfg.StableNodeID, size int64, name string, r io.Reader) error
	lastMaskedPrefs   *ipn.MaskedPrefs
	editPrefsErr      error
	startLoginCalled  int
	startLoginAuthURL string
}

func (f *fakeTailscaleClient) Status(ctx context.Context) (*ipnstate.Status, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.statusErr != nil {
		return nil, f.statusErr
	}
	return f.status, nil
}

func (f *fakeTailscaleClient) FileTargets(ctx context.Context) ([]apitype.FileTarget, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.fileTargets, f.fileTargetsErr
}

func (f *fakeTailscaleClient) Ping(ctx context.Context, ip netip.Addr, pingtype tailcfg.PingType) (*ipnstate.PingResult, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.pingErr != nil {
		return nil, f.pingErr
	}
	return f.pingRes, nil
}

func (f *fakeTailscaleClient) PushFile(ctx context.Context, target tailcfg.StableNodeID, size int64, name string, r io.Reader) error {
	f.mu.Lock()
	fn := f.pushFn
	f.mu.Unlock()
	if fn != nil {
		return fn(ctx, target, size, name, r)
	}
	_, err := io.Copy(io.Discard, r)
	return err
}

func (f *fakeTailscaleClient) EditPrefs(ctx context.Context, mp *ipn.MaskedPrefs) (*ipn.Prefs, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.lastMaskedPrefs = mp
	return nil, f.editPrefsErr
}

func (f *fakeTailscaleClient) StartLoginInteractive(ctx context.Context) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.startLoginCalled++
	if f.status != nil && f.startLoginAuthURL != "" {
		f.status.AuthURL = f.startLoginAuthURL
	}
	return nil
}

type fakeTailscaleBackend struct {
	name      string
	dropDir   string
	startErr  error
	client    tailscaleClient
	clientErr error
	startedBg bool
	ensureErr error
}

func (b *fakeTailscaleBackend) Name() string     { return b.name }
func (b *fakeTailscaleBackend) StartBackground() { b.startedBg = true }
func (b *fakeTailscaleBackend) EnsureStarted(ctx context.Context) error {
	return b.ensureErr
}
func (b *fakeTailscaleBackend) StartError() error                { return b.startErr }
func (b *fakeTailscaleBackend) Client() (tailscaleClient, error) { return b.client, b.clientErr }
func (b *fakeTailscaleBackend) DropDir() string                  { return b.dropDir }

func withTailscaleBackend(t *testing.T, backend tailscaleBackend) {
	t.Helper()
	prev := lookupTailscaleBackend
	lookupTailscaleBackend = func() tailscaleBackend { return backend }
	taildropHistoryMu.Lock()
	taildropHistory = nil
	taildropHistoryMu.Unlock()
	t.Cleanup(func() {
		lookupTailscaleBackend = prev
		taildropHistoryMu.Lock()
		taildropHistory = nil
		taildropHistoryMu.Unlock()
	})
}

func TestTailscaleStatusStatesSortingAndShareeFiltering(t *testing.T) {
	withTailscaleBackend(t, nil)
	status, err := handleTailscaleStatus()
	if err != nil || status.Configured || status.BackendState != "NotConfigured" {
		t.Fatalf("not configured = %+v, err=%v", status, err)
	}

	starting := &fakeTailscaleBackend{name: "FLCLASH-TAILSCALE", clientErr: errors.New("not ready")}
	withTailscaleBackend(t, starting)
	status, err = handleTailscaleStatus()
	if err != nil || !status.Configured || status.BackendState != "Starting" || !starting.startedBg {
		t.Fatalf("starting = %+v, err=%v, startedBg=%v", status, err, starting.startedBg)
	}

	errored := &fakeTailscaleBackend{name: "FLCLASH-TAILSCALE", startErr: errors.New("state locked")}
	withTailscaleBackend(t, errored)
	status, err = handleTailscaleStatus()
	if err != nil || status.BackendState != "Error" || len(status.Health) != 1 {
		t.Fatalf("error = %+v, err=%v", status, err)
	}

	kSelf := key.NewNode().Public()
	kZeta := key.NewNode().Public()
	kAlpha := key.NewNode().Public()
	kOffline := key.NewNode().Public()
	kSharee := key.NewNode().Public()
	ipSelf := netip.MustParseAddr("100.64.0.1")
	ipAlpha := netip.MustParseAddr("100.64.0.2")
	ipZeta := netip.MustParseAddr("100.64.0.3")
	ipOffline := netip.MustParseAddr("100.64.0.4")

	fc := &fakeTailscaleClient{
		status: &ipnstate.Status{
			BackendState:   "Running",
			MagicDNSSuffix: "tail123.ts.net",
			CurrentTailnet: &ipnstate.TailnetStatus{Name: "my.tailnet", MagicDNSEnabled: true},
			Health:         []string{"warning one"},
			Self: &ipnstate.PeerStatus{
				ID: "self-id", HostName: "my-mac", DNSName: "my-mac.tail123.ts.net.",
				TailscaleIPs: []netip.Addr{ipSelf}, Online: true,
			},
			Peer: map[key.NodePublic]*ipnstate.PeerStatus{
				kZeta: {
					ID: "id-zeta", HostName: "zeta", TailscaleIPs: []netip.Addr{ipZeta},
					Online: true, CurAddr: "1.2.3.4:41641", ExitNodeOption: true,
				},
				kAlpha: {
					ID: "id-alpha", HostName: "alpha", TailscaleIPs: []netip.Addr{ipAlpha},
					Online: true, Relay: "sfo",
				},
				kOffline: {
					ID: "id-offline", HostName: "aardvark", TailscaleIPs: []netip.Addr{ipOffline},
					Online: false,
				},
				kSharee: {
					ID: "id-sharee", HostName: "shared-box", Online: true, ShareeNode: true,
				},
			},
		},
		fileTargets: []apitype.FileTarget{
			{Node: &tailcfg.Node{StableID: "id-alpha"}},
		},
	}
	_ = kSelf
	withTailscaleBackend(t, &fakeTailscaleBackend{name: "FLCLASH-TAILSCALE", dropDir: "/tmp/drop", client: fc})
	status, err = handleTailscaleStatus()
	if err != nil {
		t.Fatalf("running status = %v", err)
	}
	if status.BackendState != "Running" || !status.TaildropEnabled || status.TailnetName != "my.tailnet" {
		t.Fatalf("unexpected running status: %+v", status)
	}
	if len(status.Peers) != 3 {
		t.Fatalf("got %d peers, want 3 (sharee filtered out): %+v", len(status.Peers), status.Peers)
	}
	if status.Peers[0].HostName != "alpha" || status.Peers[1].HostName != "zeta" || status.Peers[2].HostName != "aardvark" {
		t.Fatalf("unexpected peer sort order: %+v", status.Peers)
	}
	if !status.Peers[0].CanReceiveFiles || status.Peers[1].CanReceiveFiles {
		t.Fatalf("file target capability mismatch: alpha=%v zeta=%v",
			status.Peers[0].CanReceiveFiles, status.Peers[1].CanReceiveFiles)
	}
}

func TestTailscaleStartLoginPingAndSetExitNode(t *testing.T) {
	kExit := key.NewNode().Public()
	exitIP := netip.MustParseAddr("100.64.0.9")
	fc := &fakeTailscaleClient{
		status: &ipnstate.Status{
			BackendState: "NeedsLogin",
			Peer: map[key.NodePublic]*ipnstate.PeerStatus{
				kExit: {
					ID: "node-exit-1", HostName: "exit-sg",
					TailscaleIPs: []netip.Addr{exitIP}, ExitNodeOption: true,
				},
			},
		},
		startLoginAuthURL: "https://login.tailscale.com/a/test123",
		pingRes: &ipnstate.PingResult{
			IP: "100.64.0.9", NodeName: "exit-sg", LatencySeconds: 0.0125, Endpoint: "5.6.7.8:41641",
		},
	}
	withTailscaleBackend(t, &fakeTailscaleBackend{name: "FLCLASH-TAILSCALE", client: fc})

	loginRes, err := handleTailscaleStartLogin(TailscaleStartLoginParams{})
	if err != nil || loginRes.AuthURL != "https://login.tailscale.com/a/test123" || fc.startLoginCalled != 1 {
		t.Fatalf("startLogin = %+v, err=%v, calls=%d", loginRes, err, fc.startLoginCalled)
	}

	fc.startLoginAuthURL = "https://login.tailscale.com/a/fresh456"
	forcedRes, err := handleTailscaleStartLogin(TailscaleStartLoginParams{Force: true})
	if err != nil || forcedRes.AuthURL != "https://login.tailscale.com/a/fresh456" || fc.startLoginCalled != 2 {
		t.Fatalf("forced startLogin = %+v, err=%v, calls=%d", forcedRes, err, fc.startLoginCalled)
	}

	pingRes, err := handleTailscalePing(TailscalePingParams{IP: "100.64.0.9", Type: "disco", TimeoutMs: 100})
	if err != nil || !pingRes.Direct || pingRes.LatencyMs != 12.5 {
		t.Fatalf("ping = %+v, err=%v", pingRes, err)
	}
	if _, err := handleTailscalePing(TailscalePingParams{IP: "bad-ip"}); err == nil {
		t.Fatal("expected invalid IP error")
	}

	allowLan := true
	if err := handleTailscaleSetExitNode(TailscaleSetExitNodeParams{ExitNode: "100.64.0.9", AllowLANAccess: &allowLan}); err != nil {
		t.Fatalf("set exit node by IP = %v", err)
	}
	if fc.lastMaskedPrefs == nil || fc.lastMaskedPrefs.ExitNodeIP != exitIP || !fc.lastMaskedPrefs.ExitNodeAllowLANAccess {
		t.Fatalf("unexpected prefs for IP exit node: %+v", fc.lastMaskedPrefs)
	}

	if err := handleTailscaleSetExitNode(TailscaleSetExitNodeParams{ExitNode: "node-exit-1"}); err != nil {
		t.Fatalf("set exit node by StableNodeID = %v", err)
	}
	if fc.lastMaskedPrefs.ExitNodeID != "node-exit-1" {
		t.Fatalf("unexpected prefs for StableNodeID exit node: %+v", fc.lastMaskedPrefs)
	}

	if err := handleTailscaleSetExitNode(TailscaleSetExitNodeParams{ExitNode: "auto:any"}); err != nil {
		t.Fatalf("set auto exit node = %v", err)
	}
	if fc.lastMaskedPrefs.AutoExitNode == "" || !fc.lastMaskedPrefs.AutoExitNodeSet {
		t.Fatalf("unexpected prefs for auto exit node: %+v", fc.lastMaskedPrefs)
	}

	if err := handleTailscaleSetExitNode(TailscaleSetExitNodeParams{ExitNode: ""}); err != nil {
		t.Fatalf("clear exit node = %v", err)
	}
	if !fc.lastMaskedPrefs.ExitNodeIPSet || !fc.lastMaskedPrefs.ExitNodeIDSet || !fc.lastMaskedPrefs.AutoExitNodeSet ||
		fc.lastMaskedPrefs.ExitNodeID != "" || fc.lastMaskedPrefs.AutoExitNode != "" {
		t.Fatalf("clear exit node prefs did not zero all fields: %+v", fc.lastMaskedPrefs)
	}
}

func TestTailscaleSendFileOutboxConfinementEventsAndCancel(t *testing.T) {
	home := t.TempDir()
	prevHome := C.Path.HomeDir()
	C.SetHomeDir(home)
	t.Cleanup(func() { C.SetHomeDir(prevHome) })

	fc := &fakeTailscaleClient{}
	withTailscaleBackend(t, &fakeTailscaleBackend{name: "FLCLASH-TAILSCALE", client: fc})

	outbox := taildropOutboxDir()
	if err := os.MkdirAll(outbox, 0o700); err != nil {
		t.Fatal(err)
	}
	outside := filepath.Join(home, "secret.txt")
	if err := os.WriteFile(outside, []byte("secret"), 0o600); err != nil {
		t.Fatal(err)
	}
	sym := filepath.Join(outbox, "sym.bin")
	if err := os.Symlink(outside, sym); err != nil {
		t.Fatal(err)
	}

	for _, bad := range []string{"../secret.txt", outside, "sub/file.bin", "sym.bin", ""} {
		if _, err := handleTailscaleSendFile(TailscaleSendFileParams{
			TransferID: "tx-bad", TargetID: "peer-1", FileName: "ok.txt", StagedName: bad,
		}); err == nil {
			t.Fatalf("expected confinement error for %q", bad)
		}
	}

	staged := filepath.Join(outbox, "tx-ok.bin")
	if err := os.WriteFile(staged, []byte("payload-123"), 0o600); err != nil {
		t.Fatal(err)
	}
	res, err := handleTailscaleSendFile(TailscaleSendFileParams{
		TransferID: "tx-ok", TargetID: "peer-1", PeerName: "alpha", FileName: "doc.txt", StagedName: "tx-ok.bin",
	})
	if err != nil {
		t.Fatalf("handleTailscaleSendFile = %v", err)
	}
	if res.Status != "done" || res.SentBytes != 11 || res.TotalBytes != 11 {
		t.Fatalf("unexpected transfer result: %+v", res)
	}
	if _, statErr := os.Stat(staged); !os.IsNotExist(statErr) {
		t.Fatalf("staged file was not deleted after send: %v", statErr)
	}

	started := make(chan struct{})
	fc.pushFn = func(ctx context.Context, target tailcfg.StableNodeID, size int64, name string, r io.Reader) error {
		close(started)
		<-ctx.Done()
		return ctx.Err()
	}
	cancelStaged := filepath.Join(outbox, "tx-cancel.bin")
	if err := os.WriteFile(cancelStaged, []byte("cancel-me"), 0o600); err != nil {
		t.Fatal(err)
	}
	errCh := make(chan error, 1)
	go func() {
		_, err := handleTailscaleSendFile(TailscaleSendFileParams{
			TransferID: "tx-cancel", TargetID: "peer-1", PeerName: "alpha", FileName: "big.bin", StagedName: "tx-cancel.bin",
		})
		errCh <- err
	}()
	<-started
	if err := handleTailscaleCancelTransfer(TailscaleCancelTransferParams{TransferID: "tx-cancel"}); err != nil {
		t.Fatal(err)
	}
	sendErr := <-errCh
	var methodErr *MethodError
	if !errors.As(sendErr, &methodErr) || methodErr.Code != "cancelled" {
		t.Fatalf("expected cancelled MethodError, got %v", sendErr)
	}
	if _, statErr := os.Stat(cancelStaged); !os.IsNotExist(statErr) {
		t.Fatalf("staged file was not deleted after cancel: %v", statErr)
	}

	onTaildropExport("FLCLASH-TAILSCALE", "rx.txt", filepath.Join(home, "rx.txt"), 42, nil)
	history := snapshotTaildropHistory()
	if len(history) == 0 || history[0].Direction != "receive" || history[0].FileName != "rx.txt" {
		t.Fatalf("expected receive history entry, got %+v", history)
	}

	stale := filepath.Join(outbox, "leftover.bin")
	if err := os.WriteFile(stale, []byte("old"), 0o600); err != nil {
		t.Fatal(err)
	}
	clearTaildropOutbox()
	if _, statErr := os.Stat(stale); !os.IsNotExist(statErr) {
		t.Fatalf("clearTaildropOutbox did not remove leftover file: %v", statErr)
	}

	// Verify symlinked outbox directory is rejected by both sendFile and clearTaildropOutbox.
	outsideDir := t.TempDir()
	victim := filepath.Join(outsideDir, "victim.txt")
	if err := os.WriteFile(victim, []byte("do-not-touch"), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := os.RemoveAll(outbox); err != nil {
		t.Fatal(err)
	}
	if err := os.Symlink(outsideDir, outbox); err != nil {
		t.Fatal(err)
	}
	if _, err := handleTailscaleSendFile(TailscaleSendFileParams{
		TransferID: "tx-escape", TargetID: "peer-1", FileName: "victim.txt", StagedName: "victim.txt",
	}); err == nil {
		t.Fatal("expected sendFile to reject symlinked taildrop-outbox directory")
	}
	clearTaildropOutbox()
	if got, err := os.ReadFile(victim); err != nil || string(got) != "do-not-touch" {
		t.Fatalf("victim file altered or deleted through symlinked outbox: %q, err=%v", string(got), err)
	}
}
