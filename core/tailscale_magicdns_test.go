package core

import (
	"context"
	"fmt"
	"net"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/dns"
	D "github.com/miekg/dns"
)

type magicDNSTestClient struct{ calls atomic.Int32 }

func (*magicDNSTestClient) Address() string  { return "tailscale://FLCLASH-TAILSCALE" }
func (*magicDNSTestClient) ResetConnection() {}
func (c *magicDNSTestClient) ExchangeContext(_ context.Context, q *D.Msg) (*D.Msg, error) {
	c.calls.Add(1)
	r := new(D.Msg)
	r.SetReply(q)
	h := D.RR_Header{Name: q.Question[0].Name, Rrtype: q.Question[0].Qtype, Class: D.ClassINET, Ttl: 60}
	switch q.Question[0].Qtype {
	case D.TypeA:
		r.Answer = []D.RR{&D.A{Hdr: h, A: net.ParseIP("100.101.102.103")}}
	case D.TypeAAAA:
		r.Answer = []D.RR{&D.AAAA{Hdr: h, AAAA: net.ParseIP("fd7a:115c:a1e0::123")}}
	}
	return r, nil
}

func TestTailscaleMagicDNSPolicy(t *testing.T) {
	for _, tt := range []struct {
		name, mode, filter string
	}{
		{"redir-host", "redir-host", ""},
		{"default blacklist", "fake-ip", "fake-ip-filter: ['*.lan', '+.ts.net']"},
		{"explicit blacklist", "fake-ip", "fake-ip-filter-mode: blacklist\n  fake-ip-filter: ['*.lan', '+.ts.net']"},
		{"whitelist", "fake-ip", "fake-ip-filter-mode: whitelist\n  fake-ip-filter: ['example.com']"},
		{"rule before catch-all", "fake-ip", "fake-ip-filter-mode: rule\n  fake-ip-filter: ['DOMAIN-SUFFIX,ts.net,real-ip', 'MATCH,fake-ip']"},
	} {
		t.Run(tt.name, func(t *testing.T) {
			cfg, err := config.Parse([]byte(fmt.Sprintf(`
dns:
  enable: true
  ipv6: true
  enhanced-mode: %s
  nameserver: [rcode://name_error]
  nameserver-policy:
    '+.ts.net': tailscale://FLCLASH-TAILSCALE
  %s
`, tt.mode, tt.filter)))
			if err != nil {
				t.Fatal(err)
			}
			c := cfg.DNS
			client := &magicDNSTestClient{}
			t.Cleanup(dns.RegisterTailscaleDnsClient("FLCLASH-TAILSCALE", client))
			r := dns.NewResolver(dns.Config{
				Main: c.NameServer, Policy: c.NameServerPolicy, IPv6: c.IPv6,
			})
			service := dns.NewService(r, dns.NewEnhancer(dns.EnhancerConfig{
				IPv6: c.IPv6, EnhancedMode: c.EnhancedMode,
				FakeIPPool: c.FakeIPPool, FakeIPPool6: c.FakeIPPool6,
				FakeIPSkipper: c.FakeIPSkipper, FakeIPTTL: c.FakeIPTTL,
			}))
			ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
			defer cancel()
			for _, qtype := range []uint16{D.TypeA, D.TypeAAAA} {
				q := new(D.Msg)
				q.SetQuestion("mini.tail-test.ts.net.", qtype)
				answer, err := service.ServeMsg(ctx, q)
				if err != nil {
					t.Fatal(err)
				}
				if answer.Rcode != D.RcodeSuccess || len(answer.Answer) != 1 {
					t.Fatalf("expected MagicDNS answer, got %s", answer)
				}
				switch rr := answer.Answer[0].(type) {
				case *D.A:
					if !rr.A.Equal(net.ParseIP("100.101.102.103")) {
						t.Fatalf("expected real tailnet IPv4, got %s", rr.A)
					}
				case *D.AAAA:
					if !rr.AAAA.Equal(net.ParseIP("fd7a:115c:a1e0::123")) {
						t.Fatalf("expected real tailnet IPv6, got %s", rr.AAAA)
					}
				default:
					t.Fatalf("unexpected answer: %s", rr)
				}
			}
			if client.calls.Load() != 2 {
				t.Fatalf("MagicDNS transport got %d calls, want 2", client.calls.Load())
			}
			q := new(D.Msg)
			q.SetQuestion("example.com.", D.TypeA)
			answer, err := r.ExchangeContext(ctx, q)
			if err != nil || answer.Rcode != D.RcodeNameError || client.calls.Load() != 2 {
				t.Fatalf("ordinary DNS changed: answer=%v error=%v calls=%d", answer, err, client.calls.Load())
			}
			withoutPolicy := dns.NewResolver(dns.Config{Main: c.NameServer})
			q.SetQuestion("mini.tail-test.ts.net.", D.TypeA)
			answer, err = withoutPolicy.ExchangeContext(ctx, q)
			if err != nil || answer.Rcode != D.RcodeNameError {
				t.Fatalf("missing-policy fixture did not reproduce failure: %v, %v", answer, err)
			}
		})
	}
}
