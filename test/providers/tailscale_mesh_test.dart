import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod/riverpod.dart';

base class _MemoryPlatformFile extends PlatformFile {
  _MemoryPlatformFile(this._name, this._bytes);

  final String _name;
  final Uint8List _bytes;

  @override
  String get name => _name;

  @override
  Uri get uri => Uri.file(_name);

  @override
  XFile get xFile => XFile.fromData(_bytes, name: _name);

  @override
  int? lengthSync() => _bytes.length;

  @override
  Future<int?> length() async => _bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => _bytes;

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(_bytes);
}

base class _FailingStreamPlatformFile extends PlatformFile {
  _FailingStreamPlatformFile(this._name);

  final String _name;

  @override
  String get name => _name;

  @override
  Uri get uri => Uri.file(_name);

  @override
  XFile get xFile => XFile(_name);

  @override
  int? lengthSync() => null;

  @override
  Future<int?> length() async => 10;

  @override
  Future<Uint8List> readAsBytes() =>
      Future.error(const FileSystemException('read error'));

  @override
  Stream<Uint8List> readAsByteStream() =>
      Stream.error(const FileSystemException('read error'));
}

class _FakeTailscaleCoreHandler extends CoreHandlerInterface {
  final Map<CoreMethod, Object?> calls = {};
  Exception? sendFileError;
  Exception? setExitNodeError;
  void Function(Map<String, Object?> args)? onBeforeSendFileError;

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
    if (method == CoreMethod.tailscaleSetExitNode && setExitNodeError != null) {
      final err = setExitNodeError!;
      setExitNodeError = null;
      throw err;
    }
    if (method == CoreMethod.tailscaleSendFile && sendFileError != null) {
      final err = sendFileError!;
      sendFileError = null;
      onBeforeSendFileError?.call(Map<String, Object?>.from(arguments! as Map));
      onBeforeSendFileError = null;
      throw err;
    }
    final result = switch (method) {
      CoreMethod.tailscaleStatus => {
        'configured': true,
        'backend-state': 'Running',
        'tailnet-name': 'home.ts.net',
        'peers': [
          {
            'id': 'peer-1',
            'host-name': 'nas',
            'tailscale-ips': ['100.64.0.2'],
            'online': true,
            'can-receive-files': true,
          },
          {
            'id': 'peer-2',
            'host-name': 'offline-box',
            'tailscale-ips': ['100.64.0.3'],
            'online': false,
          },
        ],
        'recent-transfers': [
          {
            'transfer-id': 'rx-1',
            'direction': 'receive',
            'status': 'done',
            'file-name': 'notes.txt',
            'path': '/tmp/notes.txt',
            'sent-bytes': 12,
            'total-bytes': 12,
            'time': '2026-11-28T10:00:00Z',
          },
        ],
      },
      CoreMethod.tailscaleStartLogin => {
        'auth-url': 'https://login.tailscale.com/a/xyz',
      },
      CoreMethod.tailscalePing => {
        'ip': (arguments! as Map)['ip'],
        'latency-ms': 8.4,
        'direct': true,
        'endpoint': '1.2.3.4:41641',
      },
      CoreMethod.tailscaleSendFile => () {
        final map = arguments! as Map;
        return {
          'transfer-id': map['transfer-id'],
          'direction': 'send',
          'status': 'done',
          'file-name': map['file-name'],
          'peer-id': map['target-id'],
          'peer-name': map['peer-name'],
          'sent-bytes': 5,
          'total-bytes': 5,
          'time': '2026-11-28T10:05:00Z',
        };
      }(),
      _ => null,
    };
    return model == null ? result : model(result);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'TailscaleMesh refresh, startLogin, setExitNode, and peer pings',
    () async {
      final fake = _FakeTailscaleCoreHandler();
      final container = ProviderContainer(
        overrides: [
          coreHandlerProvider.overrideWithValue(CoreController.scoped(fake)),
        ],
      );
      addTearDown(container.dispose);

      container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
      container
          .read(tailscaleSettingProvider.notifier)
          .update((state) => state.copyWith(enable: true));

      final mesh = container.read(tailscaleMeshProvider.notifier);
      final status = await mesh.refresh();
      expect(status?.backendState, 'Running');
      expect(status?.peers.length, 2);
      expect(
        container.read(taildropTransfersProvider).single.fileName,
        'notes.txt',
      );

      final authUrl = await mesh.startLogin();
      expect(authUrl, 'https://login.tailscale.com/a/xyz');
      expect(
        container.read(tailscaleMeshProvider).status?.authUrl,
        'https://login.tailscale.com/a/xyz',
      );

      await mesh.setExitNode(exitNode: '100.64.0.2', allowLanAccess: false);
      expect(container.read(tailscaleSettingProvider).exitNode, '100.64.0.2');
      expect(
        container.read(tailscaleSettingProvider).exitNodeAllowLanAccess,
        isFalse,
      );
      expect(fake.calls[CoreMethod.tailscaleSetExitNode], {
        'exit-node': '100.64.0.2',
        'allow-lan-access': false,
      });

      fake.setExitNodeError = const CoreMethodException(
        code: 'core_error',
        message: 'not an exit node',
      );
      await expectLater(
        mesh.setExitNode(exitNode: '100.64.0.99', allowLanAccess: true),
        throwsA(isA<CoreMethodException>()),
      );
      expect(container.read(tailscaleSettingProvider).exitNode, '100.64.0.2');
      expect(
        container.read(tailscaleSettingProvider).exitNodeAllowLanAccess,
        isFalse,
      );

      final pings = container.read(tailscalePeerPingsProvider.notifier);
      await pings.pingAllOnline(status!.peers);
      final pingState = container.read(tailscalePeerPingsProvider);
      expect(pingState.results['peer-1']?.latencyMs, 8.4);
      expect(pingState.results.containsKey('peer-2'), isFalse);
    },
  );

  test(
    'TaildropTransfers sends staged files, handles cancel, and fails on disconnect',
    () async {
      final tempHome = await Directory.systemTemp.createTemp('taildrop_home_');
      final prevSupport = AppPath.supportDirectory;
      final prevTemp = AppPath.temporaryDirectory;
      final prevCache = AppPath.cacheDirectory;
      final prevDownload = AppPath.downloadDirectory;
      AppPath.supportDirectory = () async => tempHome;
      AppPath.temporaryDirectory = () async => tempHome;
      AppPath.cacheDirectory = () async => tempHome;
      AppPath.downloadDirectory = () async => tempHome;
      await appPath.rebind();
      addTearDown(() async {
        AppPath.supportDirectory = prevSupport;
        AppPath.temporaryDirectory = prevTemp;
        AppPath.cacheDirectory = prevCache;
        AppPath.downloadDirectory = prevDownload;
        await tempHome.delete(recursive: true);
      });

      final fake = _FakeTailscaleCoreHandler();
      final container = ProviderContainer(
        overrides: [
          coreHandlerProvider.overrideWithValue(CoreController.scoped(fake)),
        ],
      );
      addTearDown(container.dispose);

      const peer = TailscalePeer(
        id: 'peer-1',
        hostName: 'nas',
        tailscaleIps: ['100.64.0.2'],
        online: true,
        canReceiveFiles: true,
      );

      final transfers = container.read(taildropTransfersProvider.notifier);
      await transfers.sendFiles(
        peer: peer,
        isAndroid: false,
        showBanner: false,
        files: [
          _MemoryPlatformFile(
            'hello.txt',
            Uint8List.fromList('hello'.codeUnits),
          ),
        ],
      );
      expect(
        container.read(taildropTransfersProvider).first.status,
        TaildropTransferStatus.done,
      );
      final sendArgs = fake.calls[CoreMethod.tailscaleSendFile]! as Map;
      expect(sendArgs['file-name'], 'hello.txt');
      final outboxPath = p.join(tempHome.path, 'taildrop-outbox');
      final firstStaged = File(
        p.join(outboxPath, sendArgs['staged-name'] as String),
      );
      expect(await firstStaged.exists(), isTrue);
      await firstStaged.delete();

      await expectLater(
        transfers.sendFiles(
          peer: peer,
          isAndroid: false,
          showBanner: false,
          files: [
            _MemoryPlatformFile(
              'first.txt',
              Uint8List.fromList('1234'.codeUnits),
            ),
            _FailingStreamPlatformFile('broken.bin'),
          ],
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(await Directory(outboxPath).list().toList(), isEmpty);

      fake.sendFileError = const CoreMethodException(
        code: 'cancelled',
        message: 'cancelled',
      );
      fake.onBeforeSendFileError = (args) {
        transfers.handleEvent(
          TaildropTransfer(
            transferId: args['transfer-id']! as String,
            direction: TaildropTransferDirection.send,
            status: TaildropTransferStatus.sending,
            fileName: 'abort.bin',
            sentBytes: 2,
            totalBytes: 4,
            time: DateTime.utc(2026, 11, 28, 12),
          ),
          isDesktop: false,
          showBanner: false,
        );
      };
      await transfers.sendFiles(
        peer: peer,
        isAndroid: false,
        showBanner: false,
        files: [
          _MemoryPlatformFile('abort.bin', Uint8List.fromList([1, 2, 3, 4])),
        ],
      );
      final cancelled = container.read(taildropTransfersProvider).first;
      expect(cancelled.status, TaildropTransferStatus.cancelled);
      expect(cancelled.sentBytes, 2);
      final cancelledStaged =
          (fake.calls[CoreMethod.tailscaleSendFile]! as Map)['staged-name']
              as String;
      expect(await File(p.join(outboxPath, cancelledStaged)).exists(), isFalse);

      final stagingDir = Directory(p.join(tempHome.path, 'taildrop'));
      final desktopDest = Directory(p.join(tempHome.path, 'FlClash-Taildrop'));
      await stagingDir.create(recursive: true);
      await desktopDest.create(recursive: true);
      await File(p.join(desktopDest.path, 'report.txt')).writeAsString('old');
      final stagedRx = File(p.join(stagingDir.path, 'report.txt'));
      await stagedRx.writeAsString('fresh');

      await transfers.handleEvent(
        TaildropTransfer(
          transferId: 'rx-core-1',
          direction: TaildropTransferDirection.receive,
          status: TaildropTransferStatus.done,
          fileName: 'report.txt',
          path: stagedRx.path,
          sentBytes: 5,
          totalBytes: 5,
          time: DateTime.utc(2026, 11, 28, 13),
        ),
        isDesktop: true,
        showBanner: false,
      );
      final rxEntries = container
          .read(taildropTransfersProvider)
          .where(
            (entry) => entry.direction == TaildropTransferDirection.receive,
          )
          .toList();
      expect(rxEntries.length, 1);
      expect(rxEntries.single.transferId, 'rx-core-1');
      expect(rxEntries.single.fileName, 'report (1).txt');
      expect(rxEntries.single.path, p.join(desktopDest.path, 'report (1).txt'));

      await transfers.cancelTransfer('tx-abc');
      expect(fake.calls[CoreMethod.tailscaleCancelTransfer], {
        'transfer-id': 'tx-abc',
      });

      await transfers.handleEvent(
        TaildropTransfer(
          transferId: 'tx-live',
          direction: TaildropTransferDirection.send,
          status: TaildropTransferStatus.sending,
          fileName: 'big.iso',
          sentBytes: 50,
          totalBytes: 100,
          time: DateTime.utc(2026, 11, 28, 12),
        ),
        isDesktop: false,
        showBanner: false,
      );
      transfers.failInFlightSends();
      final failed = container
          .read(taildropTransfersProvider)
          .firstWhere((item) => item.transferId == 'tx-live');
      expect(failed.status, TaildropTransferStatus.failed);

      final shareBatchDir = Directory(p.join(tempHome.path, 'batch-share-1'));
      await shareBatchDir.create(recursive: true);
      final sharedA = File(p.join(shareBatchDir.path, 'item-0.bin'));
      final sharedB = File(p.join(shareBatchDir.path, 'item-1.bin'));
      await sharedA.writeAsString('alpha');
      await sharedB.writeAsString('beta');

      fake.sendFileError = null;
      fake.onBeforeSendFileError = null;
      final queued = <String>[];
      final sentIds = await transfers.sendLocalFiles(
        peer: peer,
        showBanner: false,
        files: [
          SharedTaildropFile(path: sharedA.path, name: 'alpha.txt', size: 5),
          SharedTaildropFile(path: sharedB.path, name: 'beta.txt', size: 4),
        ],
        onQueued: (ids) {
          queued.addAll(ids);
          unawaited(transfers.cancelTransfer(ids[1]));
        },
      );
      expect(sentIds.length, 2);
      expect(queued, sentIds);
      expect(await shareBatchDir.exists(), isFalse);
      final stateById = {
        for (final item in container.read(taildropTransfersProvider))
          item.transferId: item,
      };
      expect(stateById[sentIds[0]]?.status, TaildropTransferStatus.done);
      expect(stateById[sentIds[1]]?.status, TaildropTransferStatus.cancelled);
    },
  );
}
