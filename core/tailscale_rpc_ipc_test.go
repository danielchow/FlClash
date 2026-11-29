//go:build !android

package core

import (
	"encoding/json"
	"os"
	"path/filepath"
	"testing"

	C "github.com/metacubex/mihomo/constant"
)

func TestTailscaleSendFileAndExportDeliverIPCFrames(t *testing.T) {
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
	staged := filepath.Join(outbox, "tx-ipc.bin")
	if err := os.WriteFile(staged, []byte("ipc-data"), 0o600); err != nil {
		t.Fatal(err)
	}

	fakeIPC := &fakeConn{}
	prevConn := swapConn(fakeIPC)
	defer swapConn(prevConn)

	if _, err := handleTailscaleSendFile(TailscaleSendFileParams{
		TransferID: "tx-ipc",
		TargetID:   "peer-1",
		PeerName:   "alpha",
		FileName:   "ipc.txt",
		StagedName: "tx-ipc.bin",
	}); err != nil {
		t.Fatalf("handleTailscaleSendFile = %v", err)
	}
	onTaildropExport("FLCLASH-TAILSCALE", "rx-ipc.txt", filepath.Join(home, "rx-ipc.txt"), 9, nil)
	settleMessageBatcher()

	var sawSendDone, sawReceiveDone bool
	for _, frame := range fakeIPC.frames(t) {
		var envelope struct {
			Method    CoreMethod        `json:"method"`
			Arguments []json.RawMessage `json:"arguments"`
		}
		if json.Unmarshal(frame, &envelope) != nil {
			continue
		}
		for _, rawMsg := range envelope.Arguments {
			var msg struct {
				Type MessageType      `json:"type"`
				Data TaildropTransfer `json:"data"`
			}
			if json.Unmarshal(rawMsg, &msg) != nil || msg.Type != TaildropMessage {
				continue
			}
			if msg.Data.TransferID == "tx-ipc" && msg.Data.Status == "done" {
				sawSendDone = true
			}
			if msg.Data.Direction == "receive" && msg.Data.FileName == "rx-ipc.txt" && msg.Data.Status == "done" {
				sawReceiveDone = true
			}
		}
	}
	if !sawSendDone || !sawReceiveDone {
		t.Fatalf("IPC taildrop delivery incomplete: sawSendDone=%v sawReceiveDone=%v", sawSendDone, sawReceiveDone)
	}
}
