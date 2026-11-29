import 'dart:io';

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
import 'package:fl_clash/views/tailscale/tailscale_share_sheet.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/app_paths.dart';
import '../helpers/test_app.dart';

class _ShareSheetCoreHandler extends CoreHandlerInterface {
  final List<Map<String, Object?>> sendCalls = [];
  Map<String, Object?> statusPayload = const {
    'configured': true,
    'proxy-name': 'FLCLASH-TAILSCALE',
    'backend-state': 'Running',
    'taildrop-enabled': true,
    'peers': [
      {
        'id': 'peer-1',
        'host-name': 'mac-mini',
        'os': 'macOS',
        'tailscale-ips': ['100.64.0.2'],
        'online': true,
        'cur-addr': '192.168.1.2:41641',
        'can-receive-files': true,
      },
      {
        'id': 'peer-2',
        'host-name': 'offline-box',
        'os': 'linux',
        'tailscale-ips': ['100.64.0.3'],
        'online': false,
        'can-receive-files': true,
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
      CoreMethod.tailscaleStatus => statusPayload,
      CoreMethod.tailscaleSendFile => () {
        final args = Map<String, Object?>.from(arguments! as Map);
        sendCalls.add(args);
        return {
          'transfer-id': args['transfer-id'],
          'direction': 'send',
          'status': 'done',
          'file-name': args['file-name'],
          'peer-id': args['target-id'],
          'peer-name': args['peer-name'],
          'sent-bytes': 11,
          'total-bytes': 11,
          'time': '2026-11-29T10:00:00Z',
        };
      }(),
      _ => null,
    };
    return model == null ? result : model(result);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('taildrop_share_sheet_');
    await useAppPaths(tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  SharedTaildropBatch createBatch(String name, String content) {
    final dir = Directory(p.join(tempDir.path, 'batch-ui'));
    dir.createSync(recursive: true);
    final file = File(p.join(dir.path, 'item-0.bin'));
    file.writeAsStringSync(content);
    return SharedTaildropBatch(
      files: [
        SharedTaildropFile(path: file.path, name: name, size: content.length),
      ],
      skipped: 1,
    );
  }

  Future<void> pumpSheet(
    WidgetTester tester,
    ProviderContainer container,
    SharedTaildropBatch batch,
  ) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    globalState.container = container;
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
          home: TaildropShareSheet(batch: batch, pollInterval: Duration.zero),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('lists online peers, sends shared file, and cleans up cache', (
    tester,
  ) async {
    final batch = createBatch('photo.jpg', 'hello world');
    final fake = _ShareSheetCoreHandler();
    final container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(fake)),
        coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
        safeModeProvider.overrideWithValue(false),
        tailscaleSettingProvider.overrideWithBuild(
          (_, _) => const TailscaleProps(enable: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    await pumpSheet(tester, container, batch);

    expect(find.text('photo.jpg'), findsOneWidget);
    expect(find.text('mac-mini'), findsOneWidget);
    expect(find.text('offline-box'), findsNothing);

    await tester.tap(find.text('mac-mini'));
    for (var i = 0; i < 40 && fake.sendCalls.isEmpty; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
    }
    await tester.pump();
    await tester.pump();

    expect(fake.sendCalls.length, 1);
    expect(fake.sendCalls.single['file-name'], 'photo.jpg');
    expect(fake.sendCalls.single['target-id'], 'peer-1');
    expect(find.text('Done'), findsOneWidget);
    expect(File(batch.files.single.path).existsSync(), isFalse);
  });

  testWidgets('cleans up temp files when dismissed without sending', (
    tester,
  ) async {
    final batch = createBatch('unused.pdf', 'pdf');
    final fake = _ShareSheetCoreHandler();
    final container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(fake)),
        coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
        safeModeProvider.overrideWithValue(false),
        tailscaleSettingProvider.overrideWithBuild(
          (_, _) => const TailscaleProps(enable: false),
        ),
      ],
    );
    addTearDown(container.dispose);

    await pumpSheet(tester, container, batch);

    expect(find.text('Enable Tailscale'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    for (var i = 0; i < 40 && File(batch.files.single.path).existsSync(); i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
    }
    expect(File(batch.files.single.path).existsSync(), isFalse);
  });

  testWidgets('enables Tailscale from disabled state and shows peers', (
    tester,
  ) async {
    final batch = createBatch('doc.txt', 'abc');
    final fake = _ShareSheetCoreHandler();
    final container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(fake)),
        coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
        safeModeProvider.overrideWithValue(false),
        tailscaleSettingProvider.overrideWithBuild(
          (_, _) => const TailscaleProps(enable: false),
        ),
      ],
    );
    addTearDown(container.dispose);

    await pumpSheet(tester, container, batch);

    await tester.tap(find.text('Enable Tailscale'));
    await tester.pump();
    await tester.pump();
    expect(container.read(tailscaleSettingProvider).enable, isTrue);
    expect(find.text('mac-mini'), findsOneWidget);
  });

  testWidgets('shows safe mode notice when safe mode is active', (
    tester,
  ) async {
    final batch = createBatch('safe.txt', 'abc');
    final fake = _ShareSheetCoreHandler();
    final container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(fake)),
        coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
        safeModeProvider.overrideWithValue(true),
        tailscaleSettingProvider.overrideWithBuild(
          (_, _) => const TailscaleProps(enable: true),
        ),
      ],
    );
    addTearDown(container.dispose);

    await pumpSheet(tester, container, batch);

    expect(
      find.text('Taildrop sharing is disabled in safe mode.'),
      findsOneWidget,
    );
    expect(find.text('mac-mini'), findsNothing);
  });

  test('TaildropShareCoordinator cleans up when disposed', () async {
    final batch = createBatch('queued.txt', 'data');
    final coordinator = TaildropShareCoordinator();
    coordinator.dispose();
    coordinator.enqueue(batch);
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (File(batch.files.single.path).existsSync() &&
        DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 15));
    }
    expect(File(batch.files.single.path).existsSync(), isFalse);
  });
}
