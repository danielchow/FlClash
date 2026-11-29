import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/tailscale.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

class _TestTailscaleCoreHandler extends CoreHandlerInterface {
  final Map<CoreMethod, Object?> calls = {};
  Map<String, Object?> statusPayload = const {
    'configured': true,
    'proxy-name': 'FLCLASH-TAILSCALE',
    'backend-state': 'Running',
    'tailnet-name': 'lab.ts.net',
    'magic-dns-suffix': 'tail99.ts.net',
    'magic-dns-enabled': true,
    'taildrop-enabled': true,
    'self': {
      'id': 'self-1',
      'host-name': 'macbook',
      'tailscale-ips': ['100.64.0.1'],
      'online': true,
    },
    'peers': [
      {
        'id': 'peer-1',
        'host-name': 'nas-box',
        'dns-name': 'nas-box.tail99.ts.net.',
        'os': 'linux',
        'tailscale-ips': ['100.64.0.2'],
        'online': true,
        'cur-addr': '1.2.3.4:41641',
        'exit-node-option': true,
        'primary-routes': ['192.168.50.0/24'],
        'can-receive-files': true,
      },
      {
        'id': 'peer-2',
        'host-name': 'office-pc',
        'os': 'windows',
        'tailscale-ips': ['100.64.0.3'],
        'online': false,
      },
    ],
  };

  @override
  Future<CoreLifecycleResult> start() async => const CoreLifecycleResult(
    revision: 1,
    outcome: CoreLifecycleOutcome.applied,
  );

  @override
  Future<CoreLifecycleResult> restart() => start();

  @override
  Future<CoreLifecycleResult> stop() => start();

  @override
  Future<CoreLifecycleResult> close() => start();

  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreResultModel? model,
  }) async {
    calls[method] = arguments;
    final result = switch (method) {
      CoreMethod.tailscaleStatus => statusPayload,
      CoreMethod.tailscalePing => {
        'ip': (arguments! as Map)['ip'],
        'latency-ms': 14.2,
        'direct': true,
        'endpoint': '1.2.3.4:41641',
      },
      CoreMethod.tailscaleStartLogin => {
        'auth-url': 'https://login.tailscale.com/a/view-test',
      },
      CoreMethod.tailscaleCancelTransfer ||
      CoreMethod.tailscaleSetExitNode => null,
      _ => null,
    };
    return model == null ? result : model(result);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late _TestTailscaleCoreHandler fakeCore;

  setUp(() {
    fakeCore = _TestTailscaleCoreHandler();
    container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(fakeCore)),
      ],
    );
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(1200, 1000);
  });

  tearDown(() => container.dispose());

  Future<void> pumpView(
    WidgetTester tester, {
    bool showTaildrop = true,
    bool showAndroidStorageSettings = true,
    Future<bool?> Function()? onOpenStorageSettings,
  }) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: HostApp(
          navigatorKey: globalState.navigatorKey,
          builder: (context, child) => BannerHost(
            stacked: false,
            topInset: 0,
            child: wrapViewScopes(context, child!),
          ),
          home: TailscaleView(
            showTaildrop: showTaildrop,
            showAndroidStorageSettings: showAndroidStorageSettings,
            onOpenStorageSettings: onOpenStorageSettings,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('toggles update enable, ephemeral, and taildrop settings', (
    tester,
  ) async {
    await pumpView(tester);

    expect(container.read(tailscaleSettingProvider).enable, isFalse);
    expect(container.read(tailscaleSettingProvider).ephemeral, isFalse);
    expect(container.read(tailscaleSettingProvider).taildropEnable, isTrue);

    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text(currentAppLocalizations.taildropEnable),
          matching: find.byType(ListItem),
        ),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    expect(container.read(tailscaleSettingProvider).taildropEnable, isFalse);

    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text(currentAppLocalizations.tailscaleEnable),
          matching: find.byType(ConfigToggleItem),
        ),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    expect(container.read(tailscaleSettingProvider).enable, isTrue);

    await tester.scrollUntilVisible(
      find.text(currentAppLocalizations.tailscaleEphemeral),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text(currentAppLocalizations.tailscaleEphemeral),
          matching: find.byType(ConfigToggleItem),
        ),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    expect(container.read(tailscaleSettingProvider).ephemeral, isTrue);
  });

  testWidgets('cancelling auth key or folder input keeps saved values', (
    tester,
  ) async {
    container
        .read(tailscaleSettingProvider.notifier)
        .update(
          (_) => const TailscaleProps(enable: false, authKey: 'tskey-keep'),
        );

    await pumpView(tester);

    await tester.tap(find.text('Received files folder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(
      container.read(tailscaleSettingProvider).dropDir,
      defaultTailscaleDropDir,
    );

    await tester.scrollUntilVisible(
      find.text('Auth key'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Auth key'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(container.read(tailscaleSettingProvider).authKey, 'tskey-keep');
  });

  testWidgets(
    'editing auth key, control URL, hostname, and drop folder persists changes',
    (tester) async {
      await pumpView(tester);

      await tester.tap(find.text('Received files folder'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(EditableText).last,
        '/storage/emulated/0/Download/MyDrop',
      );
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(
        container.read(tailscaleSettingProvider).dropDir,
        '/storage/emulated/0/Download/MyDrop',
      );

      await tester.tap(find.text('Received files folder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(
        container.read(tailscaleSettingProvider).dropDir,
        defaultTailscaleDropDir,
      );

      await tester.scrollUntilVisible(
        find.text('Auth key'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Auth key'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(EditableText).last,
        '  tskey-auth-1  ',
      );
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(container.read(tailscaleSettingProvider).authKey, 'tskey-auth-1');

      await tester.tap(find.text(currentAppLocalizations.tailscaleControlUrl));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(EditableText).last,
        'https://headscale.lab.internal',
      );
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(
        container.read(tailscaleSettingProvider).controlUrl,
        'https://headscale.lab.internal',
      );

      await tester.scrollUntilVisible(
        find.text('Hostname'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Hostname'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, '  xiaomi-15  ');
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(container.read(tailscaleSettingProvider).hostname, 'xiaomi-15');
    },
  );

  testWidgets(
    'routes item validates invalid routes and persists valid entries',
    (tester) async {
      await pumpView(tester);
      final l = currentAppLocalizations;
      await tester.scrollUntilVisible(
        find.text(l.tailscaleRoutes),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final routes = find.ancestor(
        of: find.text(l.tailscaleRoutes),
        matching: find.byType(ConfigListEditItem),
      );
      final item = tester.widget<ConfigListEditItem>(routes);

      expect(item.itemValidator!('10.20.0.0/16', l), isNull);
      expect(item.itemValidator!('fd00::1', l), isNull);
      expect(
        item.itemValidator!('not-a-route', l),
        l.tailscaleRoutesInvalid('not-a-route'),
      );

      item.onChanged(tester.element(routes) as WidgetRef, const [
        '10.20.0.0/16',
        '192.168.10.5',
      ]);
      await tester.pump();
      expect(container.read(tailscaleSettingProvider).routes, [
        '10.20.0.0/16',
        '192.168.10.5',
      ]);
    },
  );

  testWidgets(
    'storage settings failure shows error banner and hide flags work',
    (tester) async {
      var called = 0;
      await pumpView(
        tester,
        showTaildrop: true,
        showAndroidStorageSettings: true,
        onOpenStorageSettings: () async {
          called++;
          return false;
        },
      );

      await tester.tap(find.text('Receive files with Taildrop'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(called, 1);
      expect(
        find.text(currentAppLocalizations.tailscaleTaildropSettingsFailed),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();

      await pumpView(
        tester,
        showTaildrop: false,
        showAndroidStorageSettings: false,
      );
      expect(find.text('Received files folder'), findsNothing);
      expect(find.text('Receive files with Taildrop'), findsNothing);
    },
  );

  testWidgets(
    'live mesh renders peers, opens peer diagnostics, pings, adds subnet route, and cancels transfer',
    (tester) async {
      container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
      container
          .read(tailscaleSettingProvider.notifier)
          .update((state) => state.copyWith(enable: true));
      await container
          .read(taildropTransfersProvider.notifier)
          .handleEvent(
            TaildropTransfer(
              transferId: 'tx-active',
              direction: TaildropTransferDirection.send,
              status: TaildropTransferStatus.sending,
              fileName: 'backup.tar',
              peerName: 'nas-box',
              sentBytes: 512,
              totalBytes: 1024,
              time: DateTime.utc(2026, 11, 28, 12),
            ),
            isDesktop: false,
            showBanner: false,
          );

      await pumpView(tester, showAndroidStorageSettings: false);
      expect(find.text('macbook'), findsOneWidget);
      expect(find.text('nas-box'), findsOneWidget);
      expect(find.text('office-pc'), findsOneWidget);
      expect(find.text('backup.tar'), findsOneWidget);

      await tester.tap(find.byTooltip(currentAppLocalizations.cancel).first);
      await tester.pumpAndSettle();
      expect(fakeCore.calls[CoreMethod.tailscaleCancelTransfer], {
        'transfer-id': 'tx-active',
      });

      await tester.tap(find.text('nas-box'));
      await tester.pumpAndSettle();

      expect(find.text('192.168.50.0/24'), findsOneWidget);
      await tester.tap(find.text(currentAppLocalizations.tailscalePing).last);
      await tester.pumpAndSettle();
      expect(find.text('14.2 ms'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('192.168.50.0/24'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('192.168.50.0/24'));
      await tester.pumpAndSettle();
      expect(
        container.read(tailscaleSettingProvider).routes,
        contains('192.168.50.0/24'),
      );
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
    },
  );
}
