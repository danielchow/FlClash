package core

import (
	"context"
	"errors"
	"fmt"
	"io"
	"net/netip"
	"os"
	"path/filepath"
	"sort"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/tailscale/client/local"
	"github.com/metacubex/tailscale/client/tailscale/apitype"
	"github.com/metacubex/tailscale/ipn"
	"github.com/metacubex/tailscale/ipn/ipnstate"
	"github.com/metacubex/tailscale/tailcfg"
)

const (
	managedTailscaleName       = "FLCLASH-TAILSCALE"
	taildropOutboxDirName      = "taildrop-outbox"
	maxTaildropHistory         = 50
	taildropProgressInterval   = 250 * time.Millisecond
	tailscaleStatusTimeout     = 3 * time.Second
	tailscaleTargetsTimeout    = 2 * time.Second
	tailscaleLoginPollTimeout  = 5 * time.Second
	tailscaleDefaultPingMs     = 5000
	tailscaleMinPingMs         = 500
	tailscaleMaxPingMs         = 15000
	tailscaleExitNodeTimeout   = 10 * time.Second
	tailscaleStartLoginTimeout = 10 * time.Second
)

type tailscaleClient interface {
	Status(ctx context.Context) (*ipnstate.Status, error)
	FileTargets(ctx context.Context) ([]apitype.FileTarget, error)
	Ping(ctx context.Context, ip netip.Addr, pingtype tailcfg.PingType) (*ipnstate.PingResult, error)
	PushFile(ctx context.Context, target tailcfg.StableNodeID, size int64, name string, r io.Reader) error
	EditPrefs(ctx context.Context, mp *ipn.MaskedPrefs) (*ipn.Prefs, error)
	StartLoginInteractive(ctx context.Context) error
}

type tailscaleLocalClientAdapter interface {
	Name() string
	StartBackground()
	EnsureStarted(ctx context.Context) error
	StartError() error
	LocalClient() (*local.Client, error)
	DropDir() string
}

type tailscaleBackend interface {
	Name() string
	StartBackground()
	EnsureStarted(ctx context.Context) error
	StartError() error
	Client() (tailscaleClient, error)
	DropDir() string
}

type localClientBackend struct {
	adapter tailscaleLocalClientAdapter
}

func (b localClientBackend) Name() string     { return b.adapter.Name() }
func (b localClientBackend) StartBackground() { b.adapter.StartBackground() }
func (b localClientBackend) EnsureStarted(ctx context.Context) error {
	return b.adapter.EnsureStarted(ctx)
}
func (b localClientBackend) StartError() error                { return b.adapter.StartError() }
func (b localClientBackend) DropDir() string                  { return b.adapter.DropDir() }
func (b localClientBackend) Client() (tailscaleClient, error) { return b.adapter.LocalClient() }

var (
	taildropHistoryMu sync.Mutex
	taildropHistory   []TaildropTransfer
	taildropExportSeq atomic.Uint64

	activeTaildropSendsMu sync.Mutex
	activeTaildropSends   = map[string]context.CancelFunc{}

	lookupTailscaleBackend = findManagedTailscaleBackend
)

func findManagedTailscaleBackend() tailscaleBackend {
	if proxy := lookupProxy(managedTailscaleName); proxy != nil {
		if backend := backendFromAdapter(unwrapAdapter(proxy.Adapter())); backend != nil {
			return backend
		}
	}
	var found tailscaleBackend
	visitUnwrappedAdapters(func(adapter constant.ProxyAdapter) {
		if found != nil {
			return
		}
		found = backendFromAdapter(adapter)
	})
	return found
}

func backendFromAdapter(adapter constant.ProxyAdapter) tailscaleBackend {
	if adapter == nil {
		return nil
	}
	if b, ok := adapter.(tailscaleBackend); ok {
		return b
	}
	if a, ok := adapter.(tailscaleLocalClientAdapter); ok {
		return localClientBackend{adapter: a}
	}
	return nil
}

func recordTaildropHistory(transfer TaildropTransfer) {
	taildropHistoryMu.Lock()
	defer taildropHistoryMu.Unlock()
	for i := range taildropHistory {
		if taildropHistory[i].TransferID == transfer.TransferID && transfer.TransferID != "" {
			taildropHistory[i] = transfer
			return
		}
	}
	taildropHistory = append([]TaildropTransfer{transfer}, taildropHistory...)
	if len(taildropHistory) > maxTaildropHistory {
		taildropHistory = taildropHistory[:maxTaildropHistory]
	}
}

func snapshotTaildropHistory() []TaildropTransfer {
	taildropHistoryMu.Lock()
	defer taildropHistoryMu.Unlock()
	if len(taildropHistory) == 0 {
		return []TaildropTransfer{}
	}
	out := make([]TaildropTransfer, len(taildropHistory))
	copy(out, taildropHistory)
	return out
}

func onTaildropExport(proxyName, fileName, exportedPath string, size int64, err error) {
	transfer := TaildropTransfer{
		TransferID: fmt.Sprintf("rx-%d-%d", time.Now().UnixNano(), taildropExportSeq.Add(1)),
		Direction:  "receive",
		Status:     "done",
		FileName:   fileName,
		Path:       exportedPath,
		PeerName:   proxyName,
		SentBytes:  size,
		TotalBytes: size,
		Time:       time.Now().UTC(),
	}
	if err != nil {
		transfer.Status = "failed"
		transfer.Path = ""
		transfer.Error = err.Error()
	} else if exportedPath != "" {
		// Reclaim directory and file before notifying the unprivileged desktop host.
		reclaimDirOwnership(filepath.Dir(exportedPath))
		reclaimFileOwnership(exportedPath)
		scheduleReclaimOwnership()
	}
	recordTaildropHistory(transfer)
	sendMessage(TaildropMessage, transfer)
}

func taildropOutboxDir() string {
	return filepath.Join(constant.Path.HomeDir(), taildropOutboxDirName)
}

func openTaildropOutboxRoot() (*os.Root, error) {
	homeDir := filepath.Clean(constant.Path.HomeDir())
	if homeDir == "" {
		return nil, &MethodError{Code: "invalid_arguments", Message: "home directory is not configured"}
	}
	outbox := filepath.Clean(filepath.Join(homeDir, taildropOutboxDirName))
	info, err := os.Lstat(outbox)
	if err != nil {
		return nil, err
	}
	if info.Mode()&os.ModeSymlink != 0 || !info.IsDir() {
		return nil, &MethodError{Code: "invalid_arguments", Message: "taildrop outbox must be a regular directory"}
	}
	evalHome, err := filepath.EvalSymlinks(homeDir)
	if err != nil {
		return nil, err
	}
	evalOutbox, err := filepath.EvalSymlinks(outbox)
	if err != nil {
		return nil, err
	}
	rel, err := filepath.Rel(evalHome, evalOutbox)
	if err != nil || !filepath.IsLocal(rel) || rel == "." {
		return nil, &MethodError{Code: "invalid_arguments", Message: "taildrop outbox escapes home directory"}
	}
	return os.OpenRoot(evalOutbox)
}

func clearTaildropOutbox() {
	root, err := openTaildropOutboxRoot()
	if err != nil {
		return
	}
	defer root.Close()
	dirFile, err := root.Open(".")
	if err != nil {
		return
	}
	entries, err := dirFile.ReadDir(-1)
	_ = dirFile.Close()
	if err != nil {
		return
	}
	for _, entry := range entries {
		if entry.IsDir() || !isValidSingleFileName(entry.Name()) {
			continue
		}
		_ = root.Remove(entry.Name())
	}
}

func handleTailscaleStatus() (*TailscaleStatus, error) {
	history := snapshotTaildropHistory()
	backend := lookupTailscaleBackend()
	if backend == nil {
		return &TailscaleStatus{
			Configured:      false,
			BackendState:    "NotConfigured",
			Health:          []string{},
			Peers:           []TailscalePeer{},
			RecentTransfers: history,
		}, nil
	}

	dropDir := backend.DropDir()
	base := &TailscaleStatus{
		Configured:      true,
		ProxyName:       backend.Name(),
		Health:          []string{},
		Peers:           []TailscalePeer{},
		DropDir:         dropDir,
		TaildropEnabled: dropDir != "",
		RecentTransfers: history,
	}

	if startErr := backend.StartError(); startErr != nil {
		base.BackendState = "Error"
		base.Health = []string{startErr.Error()}
		return base, nil
	}

	lc, err := backend.Client()
	if err != nil {
		backend.StartBackground()
		if startErr := backend.StartError(); startErr != nil {
			base.BackendState = "Error"
			base.Health = []string{startErr.Error()}
			return base, nil
		}
		base.BackendState = "Starting"
		return base, nil
	}

	ctx, cancel := context.WithTimeout(context.Background(), tailscaleStatusTimeout)
	defer cancel()
	st, err := lc.Status(ctx)
	if err != nil {
		if startErr := backend.StartError(); startErr != nil {
			base.BackendState = "Error"
			base.Health = []string{startErr.Error()}
			return base, nil
		}
		return nil, err
	}

	var targets map[tailcfg.StableNodeID]struct{}
	if st.BackendState == ipn.Running.String() {
		tctx, tcancel := context.WithTimeout(context.Background(), tailscaleTargetsTimeout)
		if fts, ferr := lc.FileTargets(tctx); ferr == nil {
			targets = make(map[tailcfg.StableNodeID]struct{}, len(fts))
			for _, ft := range fts {
				if ft.Node != nil {
					targets[ft.Node.StableID] = struct{}{}
				}
			}
		}
		tcancel()
	}

	base.BackendState = st.BackendState
	if base.BackendState == "" {
		base.BackendState = "NoState"
	}
	base.AuthURL = st.AuthURL
	if len(st.Health) > 0 {
		base.Health = append([]string(nil), st.Health...)
	}
	if st.CurrentTailnet != nil {
		base.TailnetName = st.CurrentTailnet.Name
		base.MagicDNSSuffix = strings.TrimSuffix(st.CurrentTailnet.MagicDNSSuffix, ".")
		base.MagicDNSEnabled = st.CurrentTailnet.MagicDNSEnabled
	} else {
		base.MagicDNSSuffix = strings.TrimSuffix(st.MagicDNSSuffix, ".")
	}
	if st.ExitNodeStatus != nil {
		base.ExitNodeID = string(st.ExitNodeStatus.ID)
	}
	if st.Self != nil {
		self := convertTailscalePeer(st.Self, nil)
		base.Self = &self
	}

	peers := make([]TailscalePeer, 0, len(st.Peer))
	for _, ps := range st.Peer {
		if ps == nil || ps.ShareeNode {
			continue
		}
		peers = append(peers, convertTailscalePeer(ps, targets))
	}
	sort.Slice(peers, func(i, j int) bool {
		if peers[i].Online != peers[j].Online {
			return peers[i].Online
		}
		if peers[i].Active != peers[j].Active {
			return peers[i].Active
		}
		li, lj := strings.ToLower(peers[i].HostName), strings.ToLower(peers[j].HostName)
		if li != lj {
			return li < lj
		}
		return peers[i].ID < peers[j].ID
	})
	base.Peers = peers
	return base, nil
}

func convertTailscalePeer(ps *ipnstate.PeerStatus, fileTargets map[tailcfg.StableNodeID]struct{}) TailscalePeer {
	ips := make([]string, 0, len(ps.TailscaleIPs))
	for _, ip := range ps.TailscaleIPs {
		ips = append(ips, ip.String())
	}
	routes := []string{}
	if ps.PrimaryRoutes != nil {
		for _, prefix := range ps.PrimaryRoutes.AsSlice() {
			routes = append(routes, prefix.String())
		}
	}
	tags := []string{}
	if ps.Tags != nil {
		tags = append(tags, ps.Tags.AsSlice()...)
	}
	canReceive := ps.TaildropTarget == ipnstate.TaildropTargetAvailable
	if fileTargets != nil {
		_, canReceive = fileTargets[ps.ID]
	}
	peer := TailscalePeer{
		ID:                  string(ps.ID),
		HostName:            ps.HostName,
		DNSName:             strings.TrimSuffix(ps.DNSName, "."),
		OS:                  ps.OS,
		TailscaleIPs:        ips,
		Online:              ps.Online,
		Active:              ps.Active,
		CurAddr:             ps.CurAddr,
		Relay:               ps.Relay,
		PeerRelay:           ps.PeerRelay,
		RxBytes:             ps.RxBytes,
		TxBytes:             ps.TxBytes,
		ExitNode:            ps.ExitNode,
		ExitNodeOption:      ps.ExitNodeOption,
		PrimaryRoutes:       routes,
		Tags:                tags,
		CanReceiveFiles:     canReceive,
		NoFileSharingReason: ps.NoFileSharingReason,
		Expired:             ps.Expired,
	}
	if !ps.LastSeen.IsZero() {
		t := ps.LastSeen.UTC()
		peer.LastSeen = &t
	}
	if !ps.LastHandshake.IsZero() {
		t := ps.LastHandshake.UTC()
		peer.LastHandshake = &t
	}
	if ps.KeyExpiry != nil && !ps.KeyExpiry.IsZero() {
		t := ps.KeyExpiry.UTC()
		peer.KeyExpiry = &t
	}
	return peer
}

func handleTailscaleStartLogin(params TailscaleStartLoginParams) (*TailscaleLoginResult, error) {
	backend := lookupTailscaleBackend()
	if backend == nil {
		return nil, &MethodError{Code: "tailscale_not_configured", Message: "tailscale is not enabled"}
	}
	ctx, cancel := context.WithTimeout(context.Background(), tailscaleStartLoginTimeout)
	defer cancel()
	if err := backend.EnsureStarted(ctx); err != nil {
		return nil, err
	}
	lc, err := backend.Client()
	if err != nil {
		return nil, err
	}
	var previousURL string
	if st, err := lc.Status(ctx); err == nil && st.AuthURL != "" {
		previousURL = st.AuthURL
		if !params.Force {
			return &TailscaleLoginResult{AuthURL: previousURL}, nil
		}
	}
	if err := lc.StartLoginInteractive(ctx); err != nil {
		return nil, err
	}
	deadline := time.NewTimer(tailscaleLoginPollTimeout)
	defer deadline.Stop()
	ticker := time.NewTicker(150 * time.Millisecond)
	defer ticker.Stop()
	for {
		if st, err := lc.Status(ctx); err == nil && st.AuthURL != "" && (!params.Force || st.AuthURL != previousURL) {
			return &TailscaleLoginResult{AuthURL: st.AuthURL}, nil
		}
		select {
		case <-ctx.Done():
			return &TailscaleLoginResult{}, ctx.Err()
		case <-deadline.C:
			return &TailscaleLoginResult{}, nil
		case <-ticker.C:
		}
	}
}

func parseTailscalePingType(raw string) (tailcfg.PingType, error) {
	switch strings.ToLower(strings.TrimSpace(raw)) {
	case "", "disco":
		return tailcfg.PingDisco, nil
	case "tsmp":
		return tailcfg.PingTSMP, nil
	case "icmp":
		return tailcfg.PingICMP, nil
	case "peerapi":
		return tailcfg.PingPeerAPI, nil
	default:
		return "", &MethodError{
			Code:    "invalid_arguments",
			Message: fmt.Sprintf("unsupported ping type: %s", raw),
		}
	}
}

func clampTimeoutMs(ms, def, minMs, maxMs int) time.Duration {
	if ms <= 0 {
		ms = def
	}
	if ms < minMs {
		ms = minMs
	}
	if ms > maxMs {
		ms = maxMs
	}
	return time.Duration(ms) * time.Millisecond
}

func handleTailscalePing(params TailscalePingParams) (*TailscalePingResult, error) {
	addr, err := netip.ParseAddr(strings.TrimSpace(params.IP))
	if err != nil {
		return nil, &MethodError{Code: "invalid_arguments", Message: fmt.Sprintf("invalid ip: %s", params.IP)}
	}
	pingType, err := parseTailscalePingType(params.Type)
	if err != nil {
		return nil, err
	}
	backend := lookupTailscaleBackend()
	if backend == nil {
		return nil, &MethodError{Code: "tailscale_not_configured", Message: "tailscale is not enabled"}
	}
	timeout := clampTimeoutMs(params.TimeoutMs, tailscaleDefaultPingMs, tailscaleMinPingMs, tailscaleMaxPingMs)
	ctx, cancel := context.WithTimeout(context.Background(), timeout)
	defer cancel()
	if err := backend.EnsureStarted(ctx); err != nil {
		return nil, err
	}
	lc, err := backend.Client()
	if err != nil {
		return nil, err
	}
	res, err := lc.Ping(ctx, addr, pingType)
	if err != nil {
		return nil, err
	}
	return &TailscalePingResult{
		IP:             res.IP,
		NodeIP:         res.NodeIP,
		NodeName:       res.NodeName,
		LatencyMs:      res.LatencySeconds * 1000.0,
		Direct:         res.Endpoint != "",
		Endpoint:       res.Endpoint,
		DERPRegionID:   res.DERPRegionID,
		DERPRegionCode: res.DERPRegionCode,
		PeerRelay:      res.PeerRelay,
		PeerAPIPort:    res.PeerAPIPort,
		Err:            res.Err,
	}, nil
}

func isValidSingleFileName(name string) bool {
	if name == "" || name == "." || name == ".." {
		return false
	}
	if filepath.Base(name) != name || !filepath.IsLocal(name) {
		return false
	}
	if strings.ContainsAny(name, `/\`) {
		return false
	}
	for _, r := range name {
		if r < 0x20 || r == 0x7f {
			return false
		}
	}
	return true
}

func openStagedOutboxFile(stagedName string) (*os.Root, *os.File, int64, error) {
	if !isValidSingleFileName(stagedName) {
		return nil, nil, 0, &MethodError{Code: "invalid_arguments", Message: "invalid staged file name"}
	}
	root, err := openTaildropOutboxRoot()
	if err != nil {
		return nil, nil, 0, err
	}
	file, err := root.Open(stagedName)
	if err != nil {
		_ = root.Close()
		return nil, nil, 0, err
	}
	info, err := file.Stat()
	if err != nil {
		_ = file.Close()
		_ = root.Close()
		return nil, nil, 0, err
	}
	if err := validateStagedOutboxFileInfo(info); err != nil {
		_ = file.Close()
		_ = root.Close()
		return nil, nil, 0, err
	}
	return root, file, info.Size(), nil
}

type progressReader struct {
	r        io.Reader
	sent     int64
	lastSent int64
	lastEmit time.Time
	emit     func(sent int64)
}

func (p *progressReader) Read(buf []byte) (int, error) {
	n, err := p.r.Read(buf)
	if n > 0 {
		p.sent += int64(n)
		now := time.Now()
		if p.sent != p.lastSent && (p.lastEmit.IsZero() || now.Sub(p.lastEmit) >= taildropProgressInterval) {
			p.lastSent = p.sent
			p.lastEmit = now
			p.emit(p.sent)
		}
	}
	return n, err
}

func registerTaildropSend(transferID string, cancel context.CancelFunc) bool {
	activeTaildropSendsMu.Lock()
	defer activeTaildropSendsMu.Unlock()
	if _, exists := activeTaildropSends[transferID]; exists {
		return false
	}
	activeTaildropSends[transferID] = cancel
	return true
}

func unregisterTaildropSend(transferID string) {
	activeTaildropSendsMu.Lock()
	delete(activeTaildropSends, transferID)
	activeTaildropSendsMu.Unlock()
}

func handleTailscaleCancelTransfer(params TailscaleCancelTransferParams) error {
	if params.TransferID == "" {
		return &MethodError{Code: "invalid_arguments", Message: "transfer-id is required"}
	}
	activeTaildropSendsMu.Lock()
	cancel := activeTaildropSends[params.TransferID]
	activeTaildropSendsMu.Unlock()
	if cancel != nil {
		cancel()
	}
	return nil
}

func handleTailscaleSendFile(params TailscaleSendFileParams) (*TaildropTransfer, error) {
	if params.TransferID == "" || params.TargetID == "" {
		return nil, &MethodError{Code: "invalid_arguments", Message: "transfer-id and target-id are required"}
	}
	if !isValidSingleFileName(params.FileName) {
		return nil, &MethodError{Code: "invalid_arguments", Message: "invalid file-name"}
	}
	root, file, size, err := openStagedOutboxFile(params.StagedName)
	if err != nil {
		return nil, err
	}
	defer func() {
		_ = file.Close()
		_ = root.Remove(params.StagedName)
		_ = root.Close()
	}()

	backend := lookupTailscaleBackend()
	if backend == nil {
		return nil, &MethodError{Code: "tailscale_not_configured", Message: "tailscale is not enabled"}
	}

	ctx, cancel := context.WithCancel(context.Background())
	if !registerTaildropSend(params.TransferID, cancel) {
		cancel()
		return nil, &MethodError{Code: "transfer_exists", Message: "transfer already in progress"}
	}
	defer func() {
		unregisterTaildropSend(params.TransferID)
		cancel()
	}()

	if err := backend.EnsureStarted(ctx); err != nil {
		if errors.Is(ctx.Err(), context.Canceled) {
			return nil, &MethodError{Code: "cancelled", Message: "transfer cancelled"}
		}
		return nil, err
	}
	lc, err := backend.Client()
	if err != nil {
		return nil, err
	}

	baseTransfer := TaildropTransfer{
		TransferID: params.TransferID,
		Direction:  "send",
		Status:     "sending",
		FileName:   params.FileName,
		PeerID:     params.TargetID,
		PeerName:   params.PeerName,
		TotalBytes: size,
		Time:       time.Now().UTC(),
	}
	sendMessage(TaildropMessage, baseTransfer)

	pr := &progressReader{
		r: file,
		emit: func(sent int64) {
			ev := baseTransfer
			ev.SentBytes = sent
			ev.Time = time.Now().UTC()
			sendMessage(TaildropMessage, ev)
		},
	}

	pushErr := lc.PushFile(ctx, tailcfg.StableNodeID(params.TargetID), size, params.FileName, pr)
	result := baseTransfer
	result.SentBytes = pr.sent
	result.Time = time.Now().UTC()
	if pushErr != nil {
		if errors.Is(ctx.Err(), context.Canceled) {
			result.Status = "cancelled"
			result.Error = "cancelled"
			recordTaildropHistory(result)
			sendMessage(TaildropMessage, result)
			return nil, &MethodError{Code: "cancelled", Message: "transfer cancelled"}
		}
		result.Status = "failed"
		result.Error = pushErr.Error()
		recordTaildropHistory(result)
		sendMessage(TaildropMessage, result)
		return nil, pushErr
	}
	result.Status = "done"
	result.SentBytes = size
	recordTaildropHistory(result)
	sendMessage(TaildropMessage, result)
	return &result, nil
}

func handleTailscaleSetExitNode(params TailscaleSetExitNodeParams) error {
	backend := lookupTailscaleBackend()
	if backend == nil {
		return &MethodError{Code: "tailscale_not_configured", Message: "tailscale is not enabled"}
	}
	ctx, cancel := context.WithTimeout(context.Background(), tailscaleExitNodeTimeout)
	defer cancel()
	if err := backend.EnsureStarted(ctx); err != nil {
		return err
	}
	lc, err := backend.Client()
	if err != nil {
		return err
	}

	exitNode := strings.TrimSpace(params.ExitNode)
	mp := &ipn.MaskedPrefs{
		ExitNodeIPSet:   true,
		ExitNodeIDSet:   true,
		AutoExitNodeSet: true,
	}
	if params.AllowLANAccess != nil {
		mp.ExitNodeAllowLANAccess = *params.AllowLANAccess
		mp.ExitNodeAllowLANAccessSet = true
	}

	if exitNode != "" {
		if auto, ok := ipn.ParseAutoExitNodeString(exitNode); ok {
			mp.AutoExitNode = auto
		} else {
			status, err := lc.Status(ctx)
			if err != nil {
				return err
			}
			if ipErr := mp.SetExitNodeIP(exitNode, status); ipErr != nil {
				var matched tailcfg.StableNodeID
				for _, ps := range status.Peer {
					if ps != nil && ps.ExitNodeOption && string(ps.ID) == exitNode {
						matched = ps.ID
						break
					}
				}
				if matched == "" {
					return ipErr
				}
				mp.ExitNodeID = matched
			}
		}
	}

	if _, err := lc.EditPrefs(ctx, mp); err != nil {
		return err
	}
	changeRoute(routeMoved)
	return nil
}
