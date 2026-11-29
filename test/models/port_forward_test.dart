import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PortForward JSON round-trip and salvaging', () {
    const rule = PortForward(
      id: 'pf-1',
      name: 'NAS Web',
      network: PortForwardNetwork.tcpUdp,
      listenHost: '::1',
      listenPort: 8443,
      targetHost: '100.64.0.2',
      targetPort: 443,
      proxy: kTailscaleName,
    );
    final restored = PortForward.fromJson(
      jsonDecode(jsonEncode(rule.toJson())) as Map<String, Object?>,
    );
    expect(restored, rule);
    expect(rule.listenAddress, '[::1]:8443');
    expect(rule.targetAddress, '100.64.0.2:443');
    expect(rule.displayTitle, 'NAS Web');

    final unnamed = rule.copyWith(name: '  ');
    expect(unnamed.displayTitle, '[::1]:8443 → 100.64.0.2:443');

    final salvaged = portForwardsSafeFromJson([
      rule.toJson(),
      {'id': 'broken', 'listen-port': 'not-a-number'},
      'not-a-map',
    ]);
    expect(salvaged, [rule]);
    expect(portForwardsSafeFromJson('invalid'), isEmpty);
  });

  test('host and port validators canonicalize IPv4 and IPv6', () {
    expect(canonicalizeListenHost(''), localhost);
    expect(canonicalizeListenHost('[::1]'), '::1');
    expect(canonicalizeListenHost('0:0:0:0:0:0:0:1'), '::1');
    expect(canonicalizeListenHost('0.0.0.0'), '0.0.0.0');
    expect(canonicalizeListenHost('fe80::1%en0'), isNull);
    expect(canonicalizeListenHost('not-an-ip'), isNull);
    expect(isValidListenHost('127.0.0.1'), isTrue);
    expect(isValidListenHost('localhost'), isFalse);

    expect(isValidTargetHost('100.64.0.2'), isTrue);
    expect(isValidTargetHost('nas.tailnet.ts.net'), isTrue);
    expect(isValidTargetHost('[fd7a:115c:a1e0::1]'), isTrue);
    expect(isValidTargetHost(''), isFalse);
    expect(isValidTargetHost('bad host'), isFalse);
    expect(isValidTargetHost('fe80::1%eth0'), isFalse);

    expect(isValidPort(1), isTrue);
    expect(isValidPort(65535), isTrue);
    expect(isValidPort(0), isFalse);
    expect(isValidPort(65536), isFalse);
    expect(isValidPort(null), isFalse);
  });

  test('findPortForwardConflict expands tcp+udp and canonicalizes IPv6', () {
    const existing = [
      PortForward(
        id: 'r1',
        name: 'Dual',
        network: PortForwardNetwork.tcpUdp,
        listenHost: '0:0:0:0:0:0:0:1',
        listenPort: 5353,
        targetHost: '1.1.1.1',
        targetPort: 53,
      ),
      PortForward(
        id: 'r2',
        name: 'TCP only',
        network: PortForwardNetwork.tcp,
        listenHost: '127.0.0.1',
        listenPort: 8080,
        targetHost: '10.0.0.1',
        targetPort: 80,
      ),
      PortForward(
        id: 'r3',
        name: 'Disabled',
        enable: false,
        network: PortForwardNetwork.tcp,
        listenHost: '127.0.0.1',
        listenPort: 9090,
        targetHost: '10.0.0.1',
        targetPort: 90,
      ),
    ];

    expect(
      findPortForwardConflict(
        const PortForward(
          id: 'new-1',
          network: PortForwardNetwork.udp,
          listenHost: '::1',
          listenPort: 5353,
          targetHost: '8.8.8.8',
          targetPort: 53,
        ),
        existing,
      )?.id,
      'r1',
    );
    expect(
      findPortForwardConflict(
        const PortForward(
          id: 'new-2',
          network: PortForwardNetwork.udp,
          listenHost: '127.0.0.1',
          listenPort: 8080,
          targetHost: '10.0.0.2',
          targetPort: 80,
        ),
        existing,
      ),
      isNull,
    );
    expect(
      findPortForwardConflict(
        const PortForward(
          id: 'r2',
          network: PortForwardNetwork.tcp,
          listenHost: '127.0.0.1',
          listenPort: 8080,
          targetHost: '10.0.0.2',
          targetPort: 81,
        ),
        existing,
      ),
      isNull,
    );
    expect(
      findPortForwardConflict(
        const PortForward(
          id: 'new-3',
          network: PortForwardNetwork.tcp,
          listenHost: '127.0.0.1',
          listenPort: 9090,
          targetHost: '10.0.0.2',
          targetPort: 90,
        ),
        existing,
      ),
      isNull,
    );
  });
}
