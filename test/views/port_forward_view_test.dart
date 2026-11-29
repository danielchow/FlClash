import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/port_forward/port_forward.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';

class _TestPortForwardCoreHandler extends CoreHandlerInterface {
  Map<String, Object?> snapshotPayload = const {
    'running': true,
    'managed': [
      {
        'id': 'pf-1',
        'state': 'listening',
        'bound-address': '127.0.0.1:8080',
        'active-connections': 2,
        'total-connections': 5,
        'upload': 2048,
        'download': 4096,
      },
      {'id': 'pf-err', 'state': 'error', 'error': 'address already in use'},
    ],
    'profile-tunnels': [
      {
        'network': ['tcp'],
        'address': '127.0.0.1:9001',
        'target': '10.0.0.5:9001',
        'proxy': 'DIRECT',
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
    final result = switch (method) {
      CoreMethod.tunnelStatus || CoreMethod.tunnelSync => snapshotPayload,
      CoreMethod.tunnelTest => {
        'ok': true,
        'latency-ms': 5.0,
        'resolved-proxy': 'DIRECT',
      },
      _ => null,
    };
    return model == null ? result : model(result);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late _TestPortForwardCoreHandler fakeCore;

  ProviderContainer buildContainer({bool safeMode = false}) {
    final c = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(fakeCore)),
        safeModeProvider.overrideWithValue(safeMode),
      ],
    );
    globalState.container = c;
    c.read(viewSizeProvider.notifier).value = const Size(1200, 1000);
    return c;
  }

  setUp(() {
    fakeCore = _TestPortForwardCoreHandler();
    container = buildContainer();
  });

  tearDown(() => container.dispose());

  Future<void> pumpView(
    WidgetTester tester, {
    ProviderContainer? activeContainer,
  }) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final scopeContainer = activeContainer ?? container;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        key: ValueKey(scopeContainer),
        container: scopeContainer,
        child: HostApp(
          navigatorKey: globalState.navigatorKey,
          builder: (context, child) => BannerHost(
            stacked: false,
            topInset: 0,
            child: wrapViewScopes(context, child!),
          ),
          home: const PortForwardView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('empty state, safe mode notice, and stopped notice render', (
    tester,
  ) async {
    await pumpView(tester);
    expect(find.text(currentAppLocalizations.portForwardEmpty), findsOneWidget);

    final safeContainer = buildContainer(safeMode: true);
    addTearDown(safeContainer.dispose);
    await pumpView(tester, activeContainer: safeContainer);
    expect(
      find.text(currentAppLocalizations.portForwardSafeModeNotice),
      findsOneWidget,
    );

    container
        .read(portForwardsProvider.notifier)
        .add(
          const PortForward(
            id: 'pf-stopped',
            name: 'Stopped Web',
            listenPort: 8080,
            targetHost: '10.0.0.1',
            targetPort: 80,
          ),
        );
    await pumpView(tester);
    expect(
      find.text(currentAppLocalizations.portForwardStoppedNotice),
      findsOneWidget,
    );
  });

  testWidgets('adds a rule through form, validates conflicts, and toggles', (
    tester,
  ) async {
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    container.read(runTimeProvider.notifier).value = 1000;
    container
        .read(portForwardsProvider.notifier)
        .add(
          const PortForward(
            id: 'pf-1',
            name: 'Web',
            listenPort: 8080,
            targetHost: '100.64.0.2',
            targetPort: 80,
            proxy: 'DIRECT',
          ),
        );
    container
        .read(portForwardsProvider.notifier)
        .add(
          const PortForward(
            id: 'pf-err',
            name: 'Conflict Port',
            listenPort: 8081,
            targetHost: '100.64.0.3',
            targetPort: 81,
          ),
        );

    await pumpView(tester);

    expect(find.text('Web'), findsOneWidget);
    expect(find.text('127.0.0.1:8080 → 100.64.0.2:80'), findsOneWidget);
    expect(find.text('address already in use'), findsOneWidget);
    expect(
      find.text(currentAppLocalizations.portForwardProfileTunnels),
      findsOneWidget,
    );
    expect(find.text('127.0.0.1:9001 → 10.0.0.5:9001'), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(container.read(portForwardsProvider).first.enable, isFalse);

    await tester.tap(find.byTooltip(currentAppLocalizations.portForwardAdd));
    await tester.pumpAndSettle();

    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'SSH');
    await tester.enterText(fields.at(1), '8081');
    await tester.enterText(fields.at(2), '100.64.0.4');
    await tester.enterText(fields.at(3), '22');

    final saveButton =
        find.byTooltip(currentAppLocalizations.save).evaluate().isNotEmpty
        ? find.byTooltip(currentAppLocalizations.save)
        : find.text(currentAppLocalizations.save);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(
      find.text(currentAppLocalizations.portForwardConflict('Conflict Port')),
      findsOneWidget,
    );

    await tester.enterText(fields.at(1), '2222');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final saved = container.read(portForwardsProvider);
    expect(saved.length, 3);
    expect(saved.last.name, 'SSH');
    expect(saved.last.listenPort, 2222);
    expect(saved.last.targetHost, '100.64.0.4');
    expect(saved.last.targetPort, 22);
  });
}
