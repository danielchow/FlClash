import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'constant.dart';
import 'file.dart';

const _shareChannel = MethodChannel('$packageName/share');

@immutable
class SharedTaildropFile {
  const SharedTaildropFile({
    required this.path,
    required this.name,
    required this.size,
  });

  final String path;
  final String name;
  final int size;

  static SharedTaildropFile? fromMap(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final path = raw['path'];
    final name = raw['name'];
    final size = raw['size'];
    if (path is! String || path.isEmpty || name is! String || name.isEmpty) {
      return null;
    }
    final byteCount = size is num ? size.toInt() : 0;
    return SharedTaildropFile(
      path: path,
      name: name,
      size: byteCount < 0 ? 0 : byteCount,
    );
  }
}

@immutable
class SharedTaildropBatch {
  const SharedTaildropBatch({required this.files, this.skipped = 0});

  final List<SharedTaildropFile> files;
  final int skipped;

  int get totalBytes => files.fold(0, (sum, item) => sum + item.size);

  static SharedTaildropBatch? fromMap(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final rawFiles = raw['files'];
    final files = <SharedTaildropFile>[];
    if (rawFiles is List) {
      for (final item in rawFiles) {
        final parsed = SharedTaildropFile.fromMap(item);
        if (parsed != null) {
          files.add(parsed);
        }
      }
    }
    final rawSkipped = raw['skipped'];
    final skipped = rawSkipped is num ? rawSkipped.toInt() : 0;
    if (files.isEmpty && skipped <= 0) {
      return null;
    }
    return SharedTaildropBatch(
      files: List.unmodifiable(files),
      skipped: skipped < 0 ? 0 : skipped,
    );
  }
}

/// Shared files handed to Android MainActivity via ACTION_SEND / SEND_MULTIPLE.
@visibleForTesting
Stream<SharedTaildropBatch> androidSharedFiles([
  MethodChannel channel = _shareChannel,
]) {
  late final StreamController<SharedTaildropBatch> controller;
  void add(Object? raw) {
    final batch = SharedTaildropBatch.fromMap(raw);
    if (batch != null) {
      controller.add(batch);
    }
  }

  controller = StreamController<SharedTaildropBatch>(
    onListen: () async {
      channel.setMethodCallHandler((call) async {
        if (call.method != 'sharedFiles') {
          throw MissingPluginException();
        }
        add(call.arguments);
      });
      final pending = await channel.invokeListMethod<Object?>(
        'takeSharedBatches',
      );
      pending?.forEach(add);
    },
    onCancel: () {
      channel.setMethodCallHandler(null);
      return controller.close();
    },
  );
  return controller.stream;
}

Future<void> cleanupSharedTaildropFiles(
  Iterable<SharedTaildropFile> files,
) async {
  final parentDirs = <String>{};
  for (final item in files) {
    if (item.path.isEmpty) {
      continue;
    }
    final file = File(item.path);
    await file.safeDelete();
    parentDirs.add(p.dirname(item.path));
  }
  for (final dirPath in parentDirs) {
    if (!p.basename(dirPath).startsWith('batch-')) {
      continue;
    }
    try {
      final dir = Directory(dirPath);
      if (await dir.exists() && await dir.list().isEmpty) {
        await dir.delete();
      }
    } catch (_) {}
  }
}

class ShareManager {
  static ShareManager? _instance;
  StreamSubscription<SharedTaildropBatch>? subscription;

  ShareManager._internal();

  @visibleForTesting
  Stream<SharedTaildropBatch> Function() sharedFilesStream = () =>
      Platform.isAndroid ? androidSharedFiles() : const Stream.empty();

  Future<void> initShareListen(
    void Function(SharedTaildropBatch batch) onSharedBatch,
  ) async {
    destroy();
    subscription = sharedFilesStream().listen(onSharedBatch);
  }

  void destroy() {
    if (subscription != null) {
      unawaited(subscription?.cancel());
      subscription = null;
    }
  }

  factory ShareManager() {
    _instance ??= ShareManager._internal();
    return _instance!;
  }
}

final shareManager = ShareManager();
