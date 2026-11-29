import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/share.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharedTaildropBatch', () {
    test('parses valid maps and ignores malformed entries', () {
      final batch = SharedTaildropBatch.fromMap({
        'files': [
          {'path': '/tmp/a.bin', 'name': 'photo.jpg', 'size': 1024},
          {'path': '', 'name': 'empty.bin', 'size': 10},
          {'path': '/tmp/b.bin', 'name': 'doc.pdf', 'size': 2048.0},
          'bad',
        ],
        'skipped': 1,
      });
      expect(batch, isNotNull);
      expect(batch!.files.length, 2);
      expect(batch.files[0].name, 'photo.jpg');
      expect(batch.files[1].size, 2048);
      expect(batch.totalBytes, 3072);
      expect(batch.skipped, 1);

      expect(
        SharedTaildropBatch.fromMap({'files': const [], 'skipped': 0}),
        isNull,
      );
      expect(SharedTaildropBatch.fromMap('invalid'), isNull);
    });
  });

  group('androidSharedFiles', () {
    const channel = MethodChannel('test/share');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    Future<void> push(Map<String, Object?> payload) async {
      await messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(MethodCall('sharedFiles', payload)),
        (_) {},
      );
    }

    test('delivers pending batches first and then pushed ones', () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return [
          {
            'files': [
              {'path': '/cache/batch-1/item-0.bin', 'name': 'a.txt', 'size': 5},
            ],
            'skipped': 0,
          },
        ];
      });

      final received = <SharedTaildropBatch>[];
      final sub = androidSharedFiles(channel).listen(received.add);
      await pumpEventQueue();

      await push({
        'files': [
          {'path': '/cache/batch-2/item-0.bin', 'name': 'b.png', 'size': 12},
        ],
        'skipped': 1,
      });
      await pumpEventQueue();

      expect(calls, ['takeSharedBatches']);
      expect(received.length, 2);
      expect(received[0].files.single.name, 'a.txt');
      expect(received[1].files.single.name, 'b.png');
      expect(received[1].skipped, 1);
      await sub.cancel();
    });
  });

  group('ShareManager', () {
    late StreamController<SharedTaildropBatch> controller;
    late List<SharedTaildropBatch> received;

    setUp(() {
      controller = StreamController<SharedTaildropBatch>.broadcast();
      received = [];
      shareManager.sharedFilesStream = () => controller.stream;
    });

    tearDown(() async {
      shareManager.destroy();
      await controller.close();
    });

    test('is a singleton and forwards batches until destroyed', () async {
      expect(ShareManager(), same(shareManager));
      await shareManager.initShareListen(received.add);

      const batch = SharedTaildropBatch(
        files: [SharedTaildropFile(path: '/x', name: 'x.txt', size: 1)],
      );
      controller.add(batch);
      await pumpEventQueue();
      expect(received, [batch]);

      shareManager.destroy();
      shareManager.destroy();
      controller.add(batch);
      await pumpEventQueue();
      expect(received.length, 1);
    });
  });

  group('cleanupSharedTaildropFiles', () {
    test('deletes staged files and removes empty batch-* directory', () async {
      final root = await Directory.systemTemp.createTemp('share_cleanup_');
      addTearDown(() async {
        if (await root.exists()) {
          await root.delete(recursive: true);
        }
      });

      final batchDir = Directory(p.join(root.path, 'batch-123'));
      await batchDir.create(recursive: true);
      final file = File(p.join(batchDir.path, 'item-0.bin'));
      await file.writeAsString('payload');

      final regularFile = File(p.join(root.path, 'keep-parent.bin'));
      await regularFile.writeAsString('payload2');

      await cleanupSharedTaildropFiles([
        SharedTaildropFile(path: file.path, name: 'a.txt', size: 7),
        SharedTaildropFile(path: regularFile.path, name: 'b.txt', size: 8),
      ]);

      expect(await file.exists(), isFalse);
      expect(await batchDir.exists(), isFalse);
      expect(await regularFile.exists(), isFalse);
      expect(await root.exists(), isTrue);
    });
  });
}
