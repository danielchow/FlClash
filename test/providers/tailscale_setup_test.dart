import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/mitm_network.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/mitm.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:yaml/yaml.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('setupPatchProvider reacts to tailscaleSettingProvider changes', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final before = container.read(setupPatchProvider);
    expect(before.tailscaleProps.enable, isFalse);

    container
        .read(tailscaleSettingProvider.notifier)
        .update((state) => state.copyWith(enable: true, hostname: 'phone'));

    final after = container.read(setupPatchProvider);
    expect(after.tailscaleProps.enable, isTrue);
    expect(after.tailscaleProps.hostname, 'phone');
  });

  test(
    'vpnRouteAddressProvider punches Tailscale routes out of private bypass',
    () async {
      final container = ProviderContainer(
        overrides: [
          mitmModuleNetworkProvider.overrideWithValue(
            const AsyncValue.data(MitmNetwork()),
          ),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(tailscaleSettingProvider.notifier)
          .update(
            (state) =>
                state.copyWith(enable: true, routes: ['192.168.88.0/24']),
          );

      final routes = await container.read(vpnRouteAddressProvider.future);
      expect(routes, contains('192.168.88.0/24'));
      expect(routes, contains('fd7a:115c:a1e0::/48'));
      expect(subtractCidrs(['192.168.1.0/24'], routes, wholeWhenEmpty: false), [
        '192.168.1.0/24',
      ]);
    },
  );

  test(
    'makeRealProfileTask injects Tailscale, updates counts, and preserves desktop IPv4-only route-address',
    () async {
      final profile = await makeRealProfileTask(
        const MakeRealProfileState(
          profilesPath: '/tmp/profiles',
          profileId: 1,
          rawConfig: {
            'proxies': [
              {
                'name': 'MY_PROXY',
                'type': 'socks5',
                'server': '127.0.0.1',
                'port': 1080,
              },
            ],
            'tun': {
              'route-address': ['1.1.1.0/24'],
            },
            'rules': ['MATCH,MY_PROXY'],
          },
          realPatchConfig: PatchClashConfig(),
          bypassPrivateRoute: true,
          appendSystemDns: false,
          proxyGroups: [],
          rules: [],
          addedRules: [],
          defaultUA: 'FlClash',
          tailscaleProps: TailscaleProps(
            enable: true,
            hostname: 'mac-node',
            routes: ['10.20.0.0/16'],
          ),
          enableTaildrop: false,
        ),
      );

      expect(profile.counts.proxies, 2);
      expect(profile.counts.rules, greaterThan(4));

      final parsed = loadYaml(profile.yaml) as YamlMap;
      final proxies = parsed['proxies'] as YamlList;
      final tsProxy = proxies.last as YamlMap;
      expect(tsProxy['name'], kTailscaleName);
      expect(tsProxy['type'], 'tailscale');
      expect(tsProxy.containsKey('drop-dir'), isFalse);

      final tun = parsed['tun'] as YamlMap;
      final routeAddr = (tun['route-address'] as YamlList).cast<String>();
      expect(
        routeAddr,
        containsAll(['1.1.1.0/24', '100.64.0.0/10', '10.20.0.0/16']),
      );
      expect(routeAddr.where((cidr) => cidr.contains(':')), isEmpty);

      final excludeAddr = (tun['route-exclude-address'] as YamlList)
          .cast<String>();
      expect(
        subtractCidrs(['10.20.0.0/16'], excludeAddr, wholeWhenEmpty: false),
        ['10.20.0.0/16'],
      );
      expect(
        subtractCidrs(
          ['fd7a:115c:a1e0::/48'],
          excludeAddr,
          wholeWhenEmpty: false,
        ),
        ['fd7a:115c:a1e0::/48'],
      );
    },
  );

  test(
    'setupPatchProvider ignores live-patched exitNode changes but reacts to controlUrl',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(tailscaleSettingProvider.notifier)
          .update((state) => state.copyWith(enable: true));
      final baseline = container.read(setupPatchProvider);

      container
          .read(tailscaleSettingProvider.notifier)
          .update(
            (state) => state.copyWith(
              exitNode: '100.64.0.5',
              exitNodeAllowLanAccess: false,
            ),
          );
      expect(container.read(setupPatchProvider), baseline);

      container
          .read(tailscaleSettingProvider.notifier)
          .update(
            (state) => state.copyWith(controlUrl: 'https://headscale.example'),
          );
      expect(
        container.read(setupPatchProvider).tailscaleProps.controlUrl,
        'https://headscale.example',
      );
    },
  );

  test(
    'sharedStateProvider carries portForwards and omits them in safeMode',
    () {
      const rule = PortForward(
        id: 'pf-1',
        listenPort: 8080,
        targetHost: '100.64.0.2',
        targetPort: 80,
      );

      final sharedOverrides = [
        mitmModuleNetworkProvider.overrideWithValue(
          const AsyncValue.data(MitmNetwork()),
        ),
        vpnOptionsProvider.overrideWithValue(const AsyncValue.loading()),
        currentProfileProvider.overrideWithValue(null),
      ];

      final normalContainer = ProviderContainer(
        overrides: [
          ...sharedOverrides,
          safeModeProvider.overrideWithValue(false),
        ],
      );
      addTearDown(normalContainer.dispose);
      normalContainer.read(portForwardsProvider.notifier).add(rule);
      expect(
        normalContainer.read(sharedStateProvider).setupParams?.portForwards,
        [rule],
      );

      final safeContainer = ProviderContainer(
        overrides: [
          ...sharedOverrides,
          safeModeProvider.overrideWithValue(true),
        ],
      );
      addTearDown(safeContainer.dispose);
      safeContainer.read(portForwardsProvider.notifier).add(rule);
      expect(
        safeContainer.read(sharedStateProvider).setupParams?.portForwards,
        isEmpty,
      );
    },
  );
}
