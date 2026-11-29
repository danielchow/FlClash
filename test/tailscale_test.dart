import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('old settings retain default Taildrop folder', () {
    final props = TailscaleProps.fromJson({
      'enable': true,
      'hostname': 'my-phone',
    });
    expect(props.dropDir, defaultTailscaleDropDir);
    expect(props.enable, isTrue);
    expect(props.hostname, 'my-phone');
  });

  test('safeFromJson salvages invalid Tailscale settings', () {
    expect(TailscaleProps.safeFromJson(null), defaultTailscaleProps);
    final salvaged = TailscaleProps.safeFromJson({
      'enable': true,
      'hostname': 123,
    });
    expect(salvaged.enable, isTrue);
    expect(salvaged.hostname, defaultTailscaleProps.hostname);
  });

  test('custom Taildrop folder survives JSON round-trip', () {
    const props = TailscaleProps(
      enable: true,
      dropDir: '/storage/emulated/0/Documents/Received files',
    );
    final restored = TailscaleProps.fromJson(
      jsonDecode(jsonEncode(props.toJson())) as Map<String, Object?>,
    );
    expect(restored, props);
    final config = applyTailscale({}, restored);
    expect((config['proxies'] as List).single['drop-dir'], props.dropDir);
  });

  test('enableTaildrop false omits Android drop-dir on desktop', () {
    final config = applyTailscale(
      {},
      const TailscaleProps(enable: true),
      enableTaildrop: false,
    );
    final node = (config['proxies'] as List).single as Map<String, dynamic>;
    expect(node.containsKey('drop-dir'), isFalse);
  });

  test('Taildrop folder is normalized and invalid imports use default', () {
    for (final path in [
      '',
      '  ',
      'relative/path',
      'content://tree/primary:Download',
      '/path\u0000bad',
      '/path\nbad',
    ]) {
      final config = applyTailscale(
        {},
        TailscaleProps(enable: true, dropDir: path),
      );
      expect(
        (config['proxies'] as List).single['drop-dir'],
        defaultTailscaleDropDir,
      );
    }
    expect(
      tailscaleDropDir(
        const TailscaleProps(dropDir: ' /storage/emulated/0/文件 '),
      ),
      '/storage/emulated/0/文件',
    );
  });

  test('Taildrop folder input validation', () {
    for (final path in [
      '',
      '  ',
      '/storage/emulated/0/Download/Received files',
      '/storage/1234-ABCD/Taildrop',
    ]) {
      expect(isTailscaleDropDirValid(path), isTrue);
    }
    for (final path in [
      'Download/Taildrop',
      'content://tree/primary:Download',
      '/path\u0000bad',
      '/path\nbad',
    ]) {
      expect(isTailscaleDropDirValid(path), isFalse);
    }
  });

  test('injects node and prepends rules, keeps existing config', () {
    final config = applyTailscale({
      'proxies': [
        {'name': 'MY_PROXY', 'type': 'ss'},
      ],
      'rules': ['MATCH,MY_PROXY'],
    }, const TailscaleProps(enable: true, authKey: 'tskey-test'));

    final proxies = config['proxies'] as List;
    expect(proxies.length, 2);
    final node = proxies.last as Map<String, dynamic>;
    expect(node['type'], 'tailscale');
    expect(node['auth-key'], 'tskey-test');
    expect(node['drop-dir'], defaultTailscaleDropDir);

    final rules = (config['rules'] as List).cast<String>();
    expect(rules.first, 'IP-CIDR,100.64.0.0/10,$kTailscaleName,no-resolve');
    expect(rules.contains('DOMAIN-SUFFIX,ts.net,$kTailscaleName'), isTrue);
    expect(rules.last, 'MATCH,MY_PROXY');
  });

  test('installs MagicDNS policy and real-IP exception by default', () {
    final config = applyTailscale({}, const TailscaleProps(enable: true));
    final dns = config['dns'] as Map;
    expect(dns['nameserver-policy'], {
      '+.ts.net': 'tailscale://$kTailscaleName',
    });
    expect(dns['fake-ip-filter'], ['+.ts.net']);
    expect(
      config['rules'],
      contains('IP-CIDR6,fd7a:115c:a1e0::/48,$kTailscaleName,no-resolve'),
    );
  });

  test(
    'MagicDNS preserves upstreams and takes priority over broad policies',
    () {
      final originalDns = {
        'enable': true,
        'enhanced-mode': 'redir-host',
        'nameserver': ['https://dns.example/dns-query'],
        'fallback': ['1.1.1.1'],
        'proxy-server-nameserver': ['9.9.9.9'],
        'nameserver-policy': {
          'rule-set:private': '192.168.1.1',
          '+.ts.net': '8.8.8.8',
          '+.corp.example': ['10.0.0.53', '10.0.0.54'],
        },
        'fake-ip-filter': ['*.lan'],
      };
      final snapshot = jsonDecode(jsonEncode(originalDns));
      final config = applyTailscale({
        'dns': originalDns,
      }, const TailscaleProps(enable: true));
      final dns = config['dns'] as Map;
      final policy = dns['nameserver-policy'] as Map;
      expect(policy.keys.first, '+.ts.net');
      expect(policy['+.ts.net'], 'tailscale://$kTailscaleName');
      expect(policy['rule-set:private'], '192.168.1.1');
      expect(policy['+.corp.example'], ['10.0.0.53', '10.0.0.54']);
      for (final key in [
        'enable',
        'enhanced-mode',
        'nameserver',
        'fallback',
        'proxy-server-nameserver',
      ]) {
        expect(dns[key], originalDns[key], reason: key);
      }
      expect(dns['fake-ip-filter'], ['*.lan', '+.ts.net']);
      expect(
        originalDns,
        snapshot,
        reason: 'do not mutate nested profile maps',
      );
    },
  );

  test('MagicDNS filter respects blacklist, whitelist and rule semantics', () {
    for (final mode in ['blacklist', 'whitelist', 'rule']) {
      final filters = mode == 'rule'
          ? ['DOMAIN-SUFFIX,lan,real-ip', 'MATCH,fake-ip']
          : ['*.lan', '*'];
      final config = applyTailscale({
        'dns': {'fake-ip-filter-mode': mode, 'fake-ip-filter': filters},
      }, const TailscaleProps(enable: true));
      final dns = config['dns'] as Map;
      expect(dns['fake-ip-filter-mode'], mode);
      expect(dns['fake-ip-filter'], switch (mode) {
        'blacklist' => [...filters, '+.ts.net'],
        'rule' => ['DOMAIN-SUFFIX,ts.net,real-ip', ...filters],
        _ => filters,
      }, reason: mode);
      expect(
        (dns['nameserver-policy'] as Map)['+.ts.net'],
        'tailscale://$kTailscaleName',
        reason: mode,
      );
    }
  });

  test('reapplying MagicDNS does not duplicate DNS exceptions', () {
    for (final mode in ['blacklist', 'rule']) {
      final config = applyTailscale({
        'dns': {'fake-ip-filter-mode': mode},
      }, const TailscaleProps(enable: true));
      final firstDns = jsonDecode(jsonEncode(config['dns']));
      applyTailscale(config, const TailscaleProps(enable: true));
      expect(config['dns'], firstDns, reason: mode);
    }
  });

  test('auth key only needed for first enrollment', () {
    final config = applyTailscale({
      'rules': [],
    }, const TailscaleProps(enable: true));
    final node = (config['proxies'] as List).single as Map<String, dynamic>;
    expect(node['type'], 'tailscale');
    expect(node.containsKey('auth-key'), isFalse);
  });

  test('routes normalize bare IPs to CIDRs and reject invalid strings', () {
    expect(normalizeTailscaleRoute('10.0.0.5'), '10.0.0.5/32');
    expect(
      normalizeTailscaleRoute('fd7a:115c:a1e0::1'),
      'fd7a:115c:a1e0::1/128',
    );
    expect(normalizeTailscaleRoute('192.168.1.0/24'), '192.168.1.0/24');
    expect(
      normalizeTailscaleRoute('fd7a:115c:a1e0::/48'),
      'fd7a:115c:a1e0::/48',
    );

    for (final bad in [
      '',
      'cafe',
      '1234',
      ':::',
      'fe80::1%eth0',
      '192.168.1.0/244',
      'example.com',
      '01.2.3.4/24',
    ]) {
      expect(normalizeTailscaleRoute(bad), isNull, reason: bad);
      expect(isTailscaleRouteValid(bad), isFalse, reason: bad);
    }

    final config = applyTailscale(
      {'rules': []},
      const TailscaleProps(
        enable: true,
        authKey: 'tskey-test',
        routes: [
          '192.168.1.0/24',
          '10.0.0.5',
          'fd7a:115c:a1e0::1',
          'cafe',
          '192.168.1.0/244',
        ],
      ),
    );
    final rules = (config['rules'] as List).cast<String>();
    expect(
      rules,
      containsAll([
        'IP-CIDR,192.168.1.0/24,$kTailscaleName,no-resolve',
        'IP-CIDR,10.0.0.5/32,$kTailscaleName,no-resolve',
        'IP-CIDR6,fd7a:115c:a1e0::1/128,$kTailscaleName,no-resolve',
      ]),
    );
    expect(
      rules.where((rule) => rule.contains('/244') || rule.contains('cafe')),
      isEmpty,
    );
  });

  test('computeTailscaleVpnRoutes punches Tailscale holes and keeps IPv6', () {
    final tsCidrs = tailscaleIncludedCidrs(
      const TailscaleProps(enable: true, routes: ['192.168.10.0/24']),
    );
    final routes = computeTailscaleVpnRoutes(
      routeAddress: const [],
      excluded: privateRouteAddress,
      tailscaleCidrs: tsCidrs,
    );
    expect(routes, contains('192.168.10.0/24'));
    expect(routes, contains('fd7a:115c:a1e0::/48'));
    // Unrelated LAN remains bypassed.
    expect(subtractCidrs(['192.168.50.0/24'], routes, wholeWhenEmpty: false), [
      '192.168.50.0/24',
    ]);

    // IPv4-only custom routeAddress must not drop non-Tailscale IPv6 (::/0).
    final ipv4Only = computeTailscaleVpnRoutes(
      routeAddress: const ['1.1.1.0/24'],
      excluded: const [],
      tailscaleCidrs: tsCidrs,
    );
    expect(
      subtractCidrs(['2001:4860:4860::8888/128'], ipv4Only),
      isEmpty,
      reason: 'non-Tailscale global IPv6 must remain routed',
    );
    expect(ipv4Only, contains('100.64.0.0/10'));
  });

  test('mergeDesktopTunRouteAddresses preserves unmentioned IP family', () {
    final tsCidrs = tailscaleIncludedCidrs(
      const TailscaleProps(enable: true, routes: ['10.20.0.0/16']),
    );
    final mergedV4 = mergeDesktopTunRouteAddresses(const [
      '1.1.1.0/24',
    ], tsCidrs);
    expect(
      mergedV4,
      containsAll(['1.1.1.0/24', '100.64.0.0/10', '10.20.0.0/16']),
    );
    expect(mergedV4.where((c) => c.contains(':')), isEmpty);

    final mergedV6 = mergeDesktopTunRouteAddresses(const [
      '2001:db8::/32',
    ], tsCidrs);
    expect(mergedV6, containsAll(['2001:db8::/32', 'fd7a:115c:a1e0::/48']));
    expect(mergedV6.where((c) => !c.contains(':')), isEmpty);
  });

  test('replaces stale tailscale node already in profile', () {
    final config = applyTailscale({
      'proxies': [
        {'name': kTailscaleName, 'type': 'tailscale', 'auth-key': 'old'},
      ],
      'rules': [],
    }, const TailscaleProps(enable: true, authKey: 'tskey-new'));

    final proxies = config['proxies'] as List;
    expect(proxies.length, 1);
    expect((proxies.first as Map)['auth-key'], 'tskey-new');
  });

  test('no-op when disabled', () {
    final raw = {
      'proxies': [
        {'name': 'MY_PROXY', 'type': 'ss'},
      ],
      'rules': ['MATCH,MY_PROXY'],
      'dns': {
        'nameserver-policy': {'+.ts.net': '192.168.1.1'},
        'fake-ip-filter': ['*.lan'],
      },
    };
    final snapshot = jsonDecode(jsonEncode(raw));
    expect(
      applyTailscale(
        Map<String, dynamic>.from(raw),
        const TailscaleProps(authKey: 'tskey-test'),
      ),
      snapshot,
    );
    expect(raw, snapshot);
  });

  test(
    'controlUrl validation, exit-node config, and setupOnly normalization',
    () {
      expect(isTailscaleControlUrlValid(''), isTrue);
      expect(
        isTailscaleControlUrlValid('https://headscale.example.com'),
        isTrue,
      );
      expect(isTailscaleControlUrlValid('http://10.0.0.1:8080'), isTrue);
      expect(isTailscaleControlUrlValid('ftp://example.com'), isFalse);
      expect(isTailscaleControlUrlValid('not-a-url'), isFalse);

      expect(normalizeTailscaleControlUrl(''), kDefaultTailscaleControlUrl);
      expect(
        normalizeTailscaleControlUrl(' https://hs.local '),
        'https://hs.local',
      );

      const props = TailscaleProps(
        enable: true,
        controlUrl: 'https://hs.local',
        exitNode: '100.64.0.9',
        exitNodeAllowLanAccess: false,
        taildropEnable: false,
        dropDir: '/Users/demo/Downloads/Taildrop',
      );
      final cfg = applyTailscale(
        {},
        props,
        dropDirOverride: kDesktopTaildropStagingDir,
      );
      final node = (cfg['proxies'] as List).single as Map<String, dynamic>;
      expect(node['control-url'], 'https://hs.local');
      expect(node['exit-node'], '100.64.0.9');
      expect(node['exit-node-allow-lan-access'], isFalse);
      expect(node.containsKey('drop-dir'), isFalse);

      final withDrop = applyTailscale(
        {},
        props.copyWith(taildropEnable: true),
        dropDirOverride: kDesktopTaildropStagingDir,
      );
      expect(
        ((withDrop['proxies'] as List).single as Map)['drop-dir'],
        kDesktopTaildropStagingDir,
      );

      expect(
        props.setupOnly(isDesktop: true),
        props.copyWith(
          exitNode: '',
          exitNodeAllowLanAccess: true,
          dropDir: defaultTailscaleDropDir,
        ),
      );
      expect(props.setupOnly(isDesktop: false).dropDir, props.dropDir);
    },
  );

  test('Windows dropDir validation and resolveDesktopTaildropDir', () {
    expect(
      isTailscaleDropDirValid(r'C:\Users\Demo\Taildrop', isWindows: true),
      isTrue,
    );
    expect(isTailscaleDropDirValid('/unix/path', isWindows: true), isFalse);
    expect(
      resolveDesktopTaildropDir(
        defaultTailscaleDropDir,
        '/home/Downloads/FlClash-Taildrop',
        isWindows: false,
      ),
      '/home/Downloads/FlClash-Taildrop',
    );
    expect(
      resolveDesktopTaildropDir(
        '/custom/drop',
        '/home/Downloads/FlClash-Taildrop',
        isWindows: false,
      ),
      '/custom/drop',
    );
  });

  test(
    'DesktopTaildropDrain moves completed files non-clobberingly and ignores partials',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'taildrop_drain_test_',
      );
      addTearDown(() => root.delete(recursive: true));
      final staging = p.join(root.path, 'staging');
      final dest = p.join(root.path, 'dest');
      await Directory(staging).create(recursive: true);
      await Directory(dest).create(recursive: true);

      await File(p.join(dest, 'report.txt')).writeAsString('existing');
      await File(p.join(staging, 'report.txt')).writeAsString('new-copy');
      await File(p.join(staging, '.hidden')).writeAsString('ignore');
      await File(p.join(staging, 'video.mp4.partial')).writeAsString('partial');

      final drain = DesktopTaildropDrain();
      final moved = await drain.drain(
        stagingDir: staging,
        destinationDir: dest,
      );
      expect(moved.length, 1);
      expect(moved.single.fileName, 'report (1).txt');
      expect(
        await File(moved.single.destinationPath).readAsString(),
        'new-copy',
      );
      expect(await File(p.join(dest, 'report.txt')).readAsString(), 'existing');
      expect(await File(p.join(staging, '.hidden')).exists(), isTrue);
      expect(await File(p.join(staging, 'video.mp4.partial')).exists(), isTrue);

      final sameDirMoved = await drain.drain(
        stagingDir: dest,
        destinationDir: dest,
      );
      expect(sameDirMoved, isEmpty);
      expect(await File(p.join(dest, 'report.txt')).exists(), isTrue);
    },
  );
}
