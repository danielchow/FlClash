import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

class _FakePortForwardCoreHandler extends CoreHandlerInterface {
  List<Map<String, Object?>> lastSyncedRules = const [];
  var statusCalls = 0;
  Map<String, Object?>? lastTestArgs;
  Exception? nextError;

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
    if (nextError case final error?) {
      nextError = null;
      throw error;
    }
    final result = switch (method) {
      CoreMethod.tunnelSync => () {
        final rawRules = ((arguments! as Map)['rules'] as List)
            .cast<Map<String, Object?>>();
        lastSyncedRules = rawRules;
        return {
          'running': true,
          'managed': [
            for (final rule in rawRules)
              {
                'id': rule['id'],
                'state': (rule['enable'] as bool? ?? true)
                    ? 'listening'
                    : 'disabled',
                'bound-address':
                    '${rule['listen-host']}:${rule['listen-port']}',
              },
          ],
          'profile-tunnels': const <Object>[],
        };
      }(),
      CoreMethod.tunnelStatus => () {
        statusCalls++;
        return {
          'running': true,
          'managed': [
            {
              'id': 'pf-1',
              'state': 'listening',
              'bound-address': '127.0.0.1:8080',
              'active-connections': 2,
              'total-connections': 5,
            },
          ],
          'profile-tunnels': const <Object>[],
        };
      }(),
      CoreMethod.tunnelTest => () {
        lastTestArgs = Map<String, Object?>.from(arguments! as Map);
        return {'ok': true, 'latency-ms': 3.5, 'resolved-proxy': 'DIRECT'};
      }(),
      _ => null,
    };
    return model == null ? result : model(result);
  }
}

void main() {
  test(
    'PortForwards CRUD and PortForwardStatusController sync/refresh/test',
    () async {
      final fakeHandler = _FakePortForwardCoreHandler();
      final container = ProviderContainer(
        overrides: [
          coreHandlerProvider.overrideWithValue(
            CoreController.scoped(fakeHandler),
          ),
          safeModeProvider.overrideWithValue(false),
        ],
      );
      addTearDown(container.dispose);

      container.read(coreStatusProvider.notifier).value = CoreStatus.connected;

      const r1 = PortForward(
        id: 'pf-1',
        name: 'Web',
        listenPort: 8080,
        targetHost: '100.64.0.2',
        targetPort: 80,
        proxy: 'DIRECT',
      );
      const r2 = PortForward(
        id: 'pf-2',
        name: 'DB',
        listenPort: 5432,
        targetHost: '100.64.0.3',
        targetPort: 5432,
      );

      final rulesNotifier = container.read(portForwardsProvider.notifier);
      rulesNotifier.add(r1);
      rulesNotifier.add(r2);
      expect(container.read(portForwardsProvider), [r1, r2]);

      final statusCtrl = container.read(
        portForwardStatusControllerProvider.notifier,
      );
      final snap = await statusCtrl.sync();
      expect(snap?.managed.length, 2);
      expect(fakeHandler.lastSyncedRules.length, 2);
      expect(
        container.read(portForwardStatusControllerProvider).listeningCount,
        2,
      );

      rulesNotifier.toggle('pf-2', false);
      expect(container.read(portForwardsProvider).last.enable, isFalse);

      rulesNotifier.updateRule(r1.copyWith(listenPort: 8081));
      expect(container.read(portForwardsProvider).first.listenPort, 8081);

      rulesNotifier.remove('pf-2');
      expect(container.read(portForwardsProvider).length, 1);

      await statusCtrl.refresh();
      expect(fakeHandler.statusCalls, 1);
      expect(
        container
            .read(portForwardStatusControllerProvider)
            .statusFor('pf-1')
            ?.activeConnections,
        2,
      );

      final testResult = await statusCtrl.testRule(r1);
      expect(testResult.ok, isTrue);
      expect(fakeHandler.lastTestArgs?['target-host'], '100.64.0.2');

      fakeHandler.nextError = const CoreMethodException(
        code: 'core_error',
        message: 'bind failed',
      );
      expect(await statusCtrl.sync(), isNull);
      expect(
        container.read(portForwardStatusControllerProvider).error,
        'bind failed',
      );

      rulesNotifier.removeIds({'pf-1'});
      expect(container.read(portForwardsProvider), isEmpty);

      final safeHandler = _FakePortForwardCoreHandler();
      final safeContainer = ProviderContainer(
        overrides: [
          coreHandlerProvider.overrideWithValue(
            CoreController.scoped(safeHandler),
          ),
          safeModeProvider.overrideWithValue(true),
        ],
      );
      addTearDown(safeContainer.dispose);
      safeContainer.read(coreStatusProvider.notifier).value =
          CoreStatus.connected;
      safeContainer.read(portForwardsProvider.notifier).add(r1);
      await safeContainer
          .read(portForwardStatusControllerProvider.notifier)
          .sync();
      expect(safeHandler.lastSyncedRules, isEmpty);
    },
  );
}
