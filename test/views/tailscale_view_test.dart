import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/tailscale.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(1200, 1000);
  });

  tearDown(() => container.dispose());

  Future<void> pumpView(
    WidgetTester tester, {
    bool showTaildrop = true,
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
            onOpenStorageSettings: onOpenStorageSettings,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('toggles update enable and ephemeral settings', (tester) async {
    await pumpView(tester);

    expect(container.read(tailscaleSettingProvider).enable, isFalse);
    expect(container.read(tailscaleSettingProvider).ephemeral, isFalse);

    final switches = find.byType(Switch);
    expect(switches, findsNWidgets(2));

    await tester.tap(switches.at(0));
    await tester.pumpAndSettle();
    expect(container.read(tailscaleSettingProvider).enable, isTrue);

    await tester.tap(switches.at(1));
    await tester.pumpAndSettle();
    expect(container.read(tailscaleSettingProvider).ephemeral, isTrue);
  });

  testWidgets('cancelling auth key or folder input keeps saved values', (
    tester,
  ) async {
    container
        .read(tailscaleSettingProvider.notifier)
        .update(
          (_) => const TailscaleProps(enable: true, authKey: 'tskey-keep'),
        );

    await pumpView(tester);

    await tester.tap(find.text('Auth key'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(container.read(tailscaleSettingProvider).authKey, 'tskey-keep');

    await tester.tap(find.text('Received files folder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(
      container.read(tailscaleSettingProvider).dropDir,
      defaultTailscaleDropDir,
    );
  });

  testWidgets('editing auth key, hostname, and drop folder persists changes', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.text('Auth key'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, '  tskey-auth-1  ');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(container.read(tailscaleSettingProvider).authKey, 'tskey-auth-1');

    await tester.tap(find.text('Hostname'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, '  xiaomi-15  ');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(container.read(tailscaleSettingProvider).hostname, 'xiaomi-15');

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
  });

  testWidgets(
    'routes item validates invalid routes and persists valid entries',
    (tester) async {
      await pumpView(tester);
      final l = currentAppLocalizations;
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
    'storage settings failure shows error banner and desktop hides Taildrop',
    (tester) async {
      var called = 0;
      await pumpView(
        tester,
        showTaildrop: true,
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

      await pumpView(tester, showTaildrop: false);
      expect(find.text('Received files folder'), findsNothing);
      expect(find.text('Receive files with Taildrop'), findsNothing);
    },
  );
}
