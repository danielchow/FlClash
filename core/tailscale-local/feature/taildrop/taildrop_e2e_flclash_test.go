package taildrop

import (
	"bytes"
	"context"
	"io"
	"net/netip"
	"net/url"
	"testing"
	"time"

	"github.com/metacubex/http"
	"github.com/metacubex/http/httptest"
	"github.com/metacubex/tailscale/tailcfg"
	"github.com/metacubex/tailscale/tstime"
	"github.com/metacubex/tailscale/types/logger"
)

type e2ePeerAPI struct {
	wireTestPeer
}

func (e2ePeerAPI) Logf(string, ...any)        {}
func (e2ePeerAPI) RemoteAddr() netip.AddrPort { return netip.MustParseAddrPort("100.64.0.2:12345") }

type e2eExtension struct {
	*Extension
}

func (e2eExtension) Clock() tstime.Clock { return tstime.StdClock{} }

func newTestExtension(t *testing.T, dir string) e2eExtension {
	t.Helper()
	if newFileOps == nil {
		t.Fatal("newFileOps is nil; fsFileOps must register on every platform")
	}
	ops, err := newFileOps(dir)
	if err != nil {
		t.Fatalf("newFileOps(%q): %v", dir, err)
	}
	e := &Extension{
		logf: logger.Discard,
	}
	e.onSelfChange((&tailcfg.Node{
		User:   1,
		CapMap: tailcfg.NodeCapMap{"https://tailscale.com/cap/file-sharing": nil},
	}).View())
	e.setMgrLocked(managerOptions{
		Logf:    logger.Discard,
		fileOps: ops,
		SendFileNotify: func() {
			e.mu.Lock()
			for _, cancel := range e.fileWaiters {
				cancel()
			}
			e.mu.Unlock()
		},
	}.New())
	t.Cleanup(func() { e.Shutdown() })
	return e2eExtension{Extension: e}
}

func TestFlClashTaildropPeerAPIPutAndResume(t *testing.T) {
	inboxDir := t.TempDir()
	senderNode := (&tailcfg.Node{StableID: "sender-1"}).View()
	peer := e2ePeerAPI{wireTestPeer: wireTestPeer{node: senderNode, sameUserUntagged: true}}

	// Phase 1: fresh receiver accepts PUT over PeerAPI and stages to disk via fsFileOps.
	fresh := newTestExtension(t, inboxDir)
	payload := []byte("Mac to FlClash Taildrop payload")
	putReq := httptest.NewRequest(http.MethodPut, "http://peer/v0/put/"+url.PathEscape("hello.txt"), bytes.NewReader(payload))
	putReq.ContentLength = int64(len(payload))
	rec := httptest.NewRecorder()
	handlePeerPutWithBackend(peer, fresh, rec, putReq)
	if rec.Code != http.StatusOK {
		t.Fatalf("PUT status = %d, body = %q", rec.Code, rec.Body.String())
	}

	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	waiting, err := fresh.AwaitWaitingFiles(ctx)
	if err != nil || len(waiting) != 1 || waiting[0].Name != "hello.txt" || waiting[0].Size != int64(len(payload)) {
		t.Fatalf("fresh AwaitWaitingFiles = %+v, %v", waiting, err)
	}

	// Simulate restart without deleting from inbox: a resumed Extension on the
	// same inbox directory must still see, open, and delete the staged file.
	fresh.Shutdown()
	resumed := newTestExtension(t, inboxDir)
	waiting, err = resumed.WaitingFiles()
	if err != nil || len(waiting) != 1 || waiting[0].Name != "hello.txt" {
		t.Fatalf("resumed WaitingFiles = %+v, %v", waiting, err)
	}
	rc, size, err := resumed.OpenFile("hello.txt")
	if err != nil {
		t.Fatalf("OpenFile: %v", err)
	}
	got, err := io.ReadAll(rc)
	rc.Close()
	if err != nil || size != int64(len(payload)) || !bytes.Equal(got, payload) {
		t.Fatalf("OpenFile got (%q, %d, %v), want (%q, %d)", got, size, err, payload, len(payload))
	}
	if err := resumed.DeleteFile("hello.txt"); err != nil {
		t.Fatalf("DeleteFile: %v", err)
	}
	waiting, err = resumed.WaitingFiles()
	if err != nil || len(waiting) != 0 {
		t.Fatalf("post-delete WaitingFiles = %+v, %v", waiting, err)
	}

	// Unauthorized peer must receive 403 Forbidden.
	unauthPeer := e2ePeerAPI{wireTestPeer: wireTestPeer{node: senderNode, sameUserUntagged: false}}
	rec = httptest.NewRecorder()
	handlePeerPutWithBackend(unauthPeer, resumed, rec, httptest.NewRequest(http.MethodPut, "http://peer/v0/put/denied.txt", bytes.NewReader(payload)))
	if rec.Code != http.StatusForbidden {
		t.Fatalf("unauthorized PUT status = %d, want 403", rec.Code)
	}
}
