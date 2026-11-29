import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:prism_ui/banner.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'config.dart';
import 'core.dart';

part 'generated/tailscale.g.dart';

const _maxTaildropTransfers = 60;

@immutable
class TailscaleMeshState {
  const TailscaleMeshState({
    this.status,
    this.loading = false,
    this.startingLogin = false,
    this.error,
  });

  final TailscaleStatus? status;
  final bool loading;
  final bool startingLogin;
  final String? error;

  TailscaleMeshState copyWith({
    TailscaleStatus? status,
    bool clearStatus = false,
    bool? loading,
    bool? startingLogin,
    String? error,
    bool clearError = false,
  }) {
    return TailscaleMeshState(
      status: clearStatus ? null : (status ?? this.status),
      loading: loading ?? this.loading,
      startingLogin: startingLogin ?? this.startingLogin,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

@Riverpod(keepAlive: true)
class TailscaleMesh extends _$TailscaleMesh {
  var _refreshing = false;
  var _generation = 0;

  @override
  TailscaleMeshState build() => const TailscaleMeshState();

  Future<TailscaleStatus?> refresh({bool silent = false}) async {
    if (_refreshing) {
      return state.status;
    }
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      return state.status;
    }
    _refreshing = true;
    final gen = ++_generation;
    if (!silent) {
      state = state.copyWith(loading: true, clearError: true);
    }
    try {
      final status = await ref.read(coreHandlerProvider).getTailscaleStatus();
      if (!ref.mounted || gen != _generation) {
        return status;
      }
      state = state.copyWith(status: status, loading: false, clearError: true);
      ref
          .read(taildropTransfersProvider.notifier)
          .syncHistory(status.recentTransfers);
      return status;
    } catch (error) {
      if (!ref.mounted || gen != _generation) {
        return null;
      }
      commonPrint.log(
        'tailscale.status failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
      state = state.copyWith(loading: false, error: _formatCoreError(error));
      return null;
    } finally {
      _refreshing = false;
    }
  }

  Future<String?> startLogin({bool force = false}) async {
    if (state.startingLogin) {
      return state.status?.authUrl;
    }
    state = state.copyWith(startingLogin: true, clearError: true);
    try {
      final result = await ref
          .read(coreHandlerProvider)
          .startTailscaleLogin(force: force);
      if (!ref.mounted) {
        return result.authUrl;
      }
      if (result.authUrl.isNotEmpty) {
        final current = state.status;
        if (current != null) {
          state = state.copyWith(
            status: current.copyWith(authUrl: result.authUrl),
            startingLogin: false,
          );
        } else {
          state = state.copyWith(startingLogin: false);
        }
        return result.authUrl;
      }
      state = state.copyWith(startingLogin: false);
      return null;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          startingLogin: false,
          error: _formatCoreError(error),
        );
      }
      rethrow;
    }
  }

  Future<void> setExitNode({
    required String exitNode,
    bool? allowLanAccess,
  }) async {
    final trimmed = exitNode.trim();
    final previous = ref.read(tailscaleSettingProvider);
    ref
        .read(tailscaleSettingProvider.notifier)
        .update(
          (current) => current.copyWith(
            exitNode: trimmed,
            exitNodeAllowLanAccess:
                allowLanAccess ?? current.exitNodeAllowLanAccess,
          ),
        );
    if (!previous.enable ||
        ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    try {
      await ref
          .read(coreHandlerProvider)
          .setTailscaleExitNode(
            exitNode: trimmed,
            allowLanAccess: allowLanAccess ?? previous.exitNodeAllowLanAccess,
          );
    } catch (_) {
      if (ref.mounted) {
        ref
            .read(tailscaleSettingProvider.notifier)
            .update(
              (current) => current.copyWith(
                exitNode: previous.exitNode,
                exitNodeAllowLanAccess: previous.exitNodeAllowLanAccess,
              ),
            );
      }
      rethrow;
    }
    if (ref.mounted) {
      unawaited(refresh(silent: true));
    }
  }
}

@immutable
class TailscalePeerPingsState {
  const TailscalePeerPingsState({
    this.results = const {},
    this.pending = const {},
    this.errors = const {},
  });

  final Map<String, TailscalePingResult> results;
  final Set<String> pending;
  final Map<String, String> errors;

  TailscalePeerPingsState copyWith({
    Map<String, TailscalePingResult>? results,
    Set<String>? pending,
    Map<String, String>? errors,
  }) {
    return TailscalePeerPingsState(
      results: results ?? this.results,
      pending: pending ?? this.pending,
      errors: errors ?? this.errors,
    );
  }
}

@Riverpod(keepAlive: true)
class TailscalePeerPings extends _$TailscalePeerPings {
  @override
  TailscalePeerPingsState build() => const TailscalePeerPingsState();

  Future<TailscalePingResult?> pingPeer(
    TailscalePeer peer, {
    TailscalePingType type = TailscalePingType.disco,
    int timeoutMs = 5000,
  }) async {
    final ip = peer.primaryIp;
    if (ip.isEmpty || state.pending.contains(peer.id)) {
      return state.results[peer.id];
    }
    state = state.copyWith(
      pending: {...state.pending, peer.id},
      errors: Map.of(state.errors)..remove(peer.id),
    );
    try {
      final result = await ref
          .read(coreHandlerProvider)
          .pingTailscalePeer(ip: ip, type: type, timeoutMs: timeoutMs);
      if (!ref.mounted) {
        return result;
      }
      final nextErrors = Map.of(state.errors);
      if (result.err.isNotEmpty) {
        nextErrors[peer.id] = result.err;
      } else {
        nextErrors.remove(peer.id);
      }
      state = state.copyWith(
        results: {...state.results, peer.id: result},
        pending: Set.of(state.pending)..remove(peer.id),
        errors: nextErrors,
      );
      return result;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          pending: Set.of(state.pending)..remove(peer.id),
          errors: {...state.errors, peer.id: _formatCoreError(error)},
        );
      }
      return null;
    }
  }

  Future<void> pingAllOnline(List<TailscalePeer> peers) async {
    final online = [
      for (final peer in peers)
        if (peer.online && peer.primaryIp.isNotEmpty) peer,
    ];
    await Future.wait([for (final peer in online) pingPeer(peer)]);
  }
}

@Riverpod(keepAlive: true)
class TaildropTransfers extends _$TaildropTransfers {
  final _desktopDrain = DesktopTaildropDrain();
  final _drainedPaths = <String, String>{};
  final _cancelledIds = <String>{};

  @override
  List<TaildropTransfer> build() => const [];

  void syncHistory(List<TaildropTransfer> history) {
    if (history.isEmpty) {
      return;
    }
    final byId = <String, TaildropTransfer>{
      for (final item in state) item.transferId: item,
    };
    for (final incoming in history) {
      final existing = byId[incoming.transferId];
      if (existing != null &&
          existing.status == TaildropTransferStatus.sending) {
        continue;
      }
      final drained = _lookupDrainedPath(incoming.path);
      byId[incoming.transferId] = drained != null
          ? incoming.copyWith(path: drained, fileName: p.basename(drained))
          : incoming;
    }
    final merged = byId.values.toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    state = merged.take(_maxTaildropTransfers).toList();
  }

  String? _lookupDrainedPath(String path) {
    if (path.isEmpty) {
      return null;
    }
    return _drainedPaths[path] ??
        _drainedPaths[p.normalize(path)] ??
        _drainedPaths[p.basename(path)];
  }

  bool _matchesDrainedFile(
    DrainedTaildropFile moved,
    String eventPath,
    String eventFileName,
  ) {
    if (eventPath.isNotEmpty) {
      if (p.equals(p.normalize(moved.sourcePath), p.normalize(eventPath))) {
        return true;
      }
      if (p.basename(moved.sourcePath) == p.basename(eventPath)) {
        return true;
      }
    }
    if (eventFileName.isNotEmpty &&
        p.basename(moved.sourcePath) == eventFileName) {
      return true;
    }
    return false;
  }

  Future<void> handleEvent(
    TaildropTransfer event, {
    bool? isDesktop,
    bool showBanner = true,
  }) async {
    final desktop = isDesktop ?? system.isDesktop;
    var updated = event;
    if (desktop &&
        event.direction == TaildropTransferDirection.receive &&
        event.status == TaildropTransferStatus.done) {
      final drained = await drainDesktopInbox(
        notifyNew: false,
        incomingEvent: event,
        isDesktop: desktop,
      );
      for (final moved in drained) {
        if (_matchesDrainedFile(moved, event.path, event.fileName)) {
          updated = event.copyWith(
            path: moved.destinationPath,
            fileName: moved.fileName,
          );
          break;
        }
      }
    }
    _upsert(updated);
    if (!showBanner) {
      return;
    }
    if (updated.direction == TaildropTransferDirection.receive) {
      if (updated.status == TaildropTransferStatus.done) {
        dialogs.showBanner(
          currentAppLocalizations.taildropReceivedFile(
            updated.fileName,
            updated.totalBytes.traffic.show,
          ),
        );
      } else if (updated.status == TaildropTransferStatus.failed &&
          updated.error.isNotEmpty) {
        dialogs.showBanner(
          currentAppLocalizations.taildropReceiveFailed(
            updated.fileName,
            updated.error,
          ),
          level: BannerLevel.error,
        );
      }
    }
  }

  Future<List<DrainedTaildropFile>> drainDesktopInbox({
    bool notifyNew = true,
    TaildropTransfer? incomingEvent,
    bool? isDesktop,
  }) async {
    if (!(isDesktop ?? system.isDesktop)) {
      return const [];
    }
    final stagingDir = await appPath.taildropStagingDirPath;
    final defaultDest = await appPath.desktopDefaultTaildropDirPath;
    final configured = ref.read(tailscaleSettingProvider).dropDir;
    final destinationDir = resolveDesktopTaildropDir(
      configured,
      defaultDest,
      isWindows: system.isWindows,
    );
    try {
      final moved = await _desktopDrain.drain(
        stagingDir: stagingDir,
        destinationDir: destinationDir,
      );
      for (final file in moved) {
        _drainedPaths[file.sourcePath] = file.destinationPath;
        _drainedPaths[p.normalize(file.sourcePath)] = file.destinationPath;
        _drainedPaths[p.basename(file.sourcePath)] = file.destinationPath;
        if (incomingEvent != null &&
            _matchesDrainedFile(
              file,
              incomingEvent.path,
              incomingEvent.fileName,
            )) {
          if (incomingEvent.path.isNotEmpty) {
            _drainedPaths[incomingEvent.path] = file.destinationPath;
            _drainedPaths[p.normalize(incomingEvent.path)] =
                file.destinationPath;
          }
          continue;
        }
        final existingIdx = state.indexWhere(
          (item) =>
              p.equals(p.normalize(item.path), p.normalize(file.sourcePath)) ||
              p.equals(
                p.normalize(item.path),
                p.normalize(file.destinationPath),
              ),
        );
        if (existingIdx != -1) {
          final current = state[existingIdx];
          _upsert(
            current.copyWith(
              path: file.destinationPath,
              fileName: file.fileName,
            ),
          );
        } else {
          _upsert(
            TaildropTransfer(
              transferId: 'rx-local-${file.destinationPath.hashCode}',
              direction: TaildropTransferDirection.receive,
              status: TaildropTransferStatus.done,
              fileName: file.fileName,
              path: file.destinationPath,
              sentBytes: file.size,
              totalBytes: file.size,
              time: file.modified,
            ),
          );
          if (notifyNew) {
            dialogs.showBanner(
              currentAppLocalizations.taildropReceivedFile(
                file.fileName,
                file.size.traffic.show,
              ),
            );
          }
        }
      }
      return moved;
    } catch (error) {
      commonPrint.log(
        'Desktop Taildrop drain failed: $error',
        logLevel: LogLevel.warning,
      );
      return const [];
    }
  }

  Future<void> sendFiles({
    required TailscalePeer peer,
    required List<PlatformFile> files,
    bool? isAndroid,
    bool showBanner = true,
  }) async {
    if (files.isEmpty) {
      return;
    }
    final android = isAndroid ?? system.isAndroid;
    await _sendSources(
      peer: peer,
      sources: [
        for (final file in files)
          (name: file.name, openRead: file.readAsByteStream),
      ],
      showBanner: showBanner,
      onStaged: () async {
        if (android) {
          await picker.clearTemporaryFiles();
        }
      },
    );
  }

  Future<List<String>> sendLocalFiles({
    required TailscalePeer peer,
    required List<SharedTaildropFile> files,
    bool showBanner = true,
    void Function(List<String> transferIds)? onQueued,
  }) async {
    if (files.isEmpty) {
      return const [];
    }
    return _sendSources(
      peer: peer,
      sources: [
        for (final file in files)
          (name: file.name, openRead: () => File(file.path).openRead()),
      ],
      showBanner: showBanner,
      onStaged: () => cleanupSharedTaildropFiles(files),
      onQueued: onQueued,
    );
  }

  Future<List<String>> _sendSources({
    required TailscalePeer peer,
    required List<({String name, Stream<List<int>> Function() openRead})>
    sources,
    required bool showBanner,
    Future<void> Function()? onStaged,
    void Function(List<String> transferIds)? onQueued,
  }) async {
    if (sources.isEmpty) {
      return const [];
    }
    final outboxDir = Directory(await appPath.taildropOutboxDirPath);
    await outboxDir.create(recursive: true);

    final stagedBatch =
        <
          ({
            String transferId,
            String fileName,
            String stagedName,
            File stagedFile,
            int totalBytes,
          })
        >[];

    try {
      for (final source in sources) {
        final safeName = _sanitizeFileName(source.name);
        final transferId = 'tx-$uniqueId';
        final stagedName = '$transferId.bin';
        final stagedFile = File(p.join(outboxDir.path, stagedName));
        final sink = stagedFile.openWrite();
        var written = 0;
        try {
          await for (final chunk in source.openRead()) {
            sink.add(chunk);
            written += chunk.length;
          }
          await sink.flush();
          await sink.close();
        } catch (_) {
          await sink.close();
          await stagedFile.safeDelete();
          rethrow;
        }
        stagedBatch.add((
          transferId: transferId,
          fileName: safeName,
          stagedName: stagedName,
          stagedFile: stagedFile,
          totalBytes: written,
        ));
      }
    } catch (_) {
      for (final staged in stagedBatch) {
        await staged.stagedFile.safeDelete();
      }
      rethrow;
    } finally {
      if (onStaged != null) {
        await onStaged();
      }
    }

    final transferIds = [for (final item in stagedBatch) item.transferId];
    final now = DateTime.now().toUtc();
    for (final item in stagedBatch) {
      _upsert(
        TaildropTransfer(
          transferId: item.transferId,
          direction: TaildropTransferDirection.send,
          status: TaildropTransferStatus.sending,
          fileName: item.fileName,
          peerId: peer.id,
          peerName: peer.displayName,
          totalBytes: item.totalBytes,
          time: now,
        ),
      );
    }
    onQueued?.call(transferIds);

    for (final item in stagedBatch) {
      final initial = state.firstWhere(
        (entry) => entry.transferId == item.transferId,
        orElse: () => TaildropTransfer(
          transferId: item.transferId,
          direction: TaildropTransferDirection.send,
          status: TaildropTransferStatus.sending,
          fileName: item.fileName,
          peerId: peer.id,
          peerName: peer.displayName,
          totalBytes: item.totalBytes,
          time: DateTime.now().toUtc(),
        ),
      );
      if (_cancelledIds.remove(item.transferId)) {
        await item.stagedFile.safeDelete();
        if (ref.mounted) {
          _upsert(
            initial.copyWith(
              status: TaildropTransferStatus.cancelled,
              error: '',
              time: DateTime.now().toUtc(),
            ),
          );
        }
        continue;
      }
      try {
        final done = await ref
            .read(coreHandlerProvider)
            .sendTaildropFile(
              transferId: item.transferId,
              targetId: peer.id,
              peerName: peer.displayName,
              fileName: item.fileName,
              stagedName: item.stagedName,
            );
        _cancelledIds.remove(item.transferId);
        if (ref.mounted) {
          _upsert(done);
          if (showBanner) {
            dialogs.showBanner(
              '${currentAppLocalizations.taildropSent}: ${done.fileName}',
            );
          }
        }
      } catch (error) {
        _cancelledIds.remove(item.transferId);
        await item.stagedFile.safeDelete();
        if (!ref.mounted) {
          continue;
        }
        final cancelled =
            error is CoreMethodException && error.code == 'cancelled';
        final current = state.firstWhere(
          (entry) => entry.transferId == item.transferId,
          orElse: () => initial,
        );
        final errMsg = cancelled ? '' : _formatCoreError(error);
        _upsert(
          current.copyWith(
            status: cancelled
                ? TaildropTransferStatus.cancelled
                : TaildropTransferStatus.failed,
            error: errMsg,
            time: DateTime.now().toUtc(),
          ),
        );
        if (showBanner && !cancelled) {
          dialogs.showBanner(
            currentAppLocalizations.failedItem(item.fileName, errMsg),
            level: BannerLevel.error,
          );
        }
      }
    }
    return transferIds;
  }

  Future<void> cancelTransfer(String transferId) async {
    _cancelledIds.add(transferId);
    try {
      await ref.read(coreHandlerProvider).cancelTaildropTransfer(transferId);
    } catch (error) {
      commonPrint.log(
        'cancelTaildropTransfer failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }

  void failInFlightSends() {
    var changed = false;
    final next = [
      for (final item in state)
        if (item.direction == TaildropTransferDirection.send &&
            item.status == TaildropTransferStatus.sending)
          () {
            changed = true;
            return item.copyWith(
              status: TaildropTransferStatus.failed,
              error: currentAppLocalizations.coreDisconnected,
              time: DateTime.now().toUtc(),
            );
          }()
        else
          item,
    ];
    if (changed) {
      state = next;
    }
  }

  void _upsert(TaildropTransfer transfer) {
    final idx = state.indexWhere(
      (item) => item.transferId == transfer.transferId,
    );
    final next = List<TaildropTransfer>.of(state);
    if (idx != -1) {
      next[idx] = transfer;
    } else {
      next.insert(0, transfer);
    }
    if (next.length > _maxTaildropTransfers) {
      next.removeRange(_maxTaildropTransfers, next.length);
    }
    state = next;
  }
}

String _sanitizeFileName(String raw) {
  final base = p
      .basename(raw.trim())
      .replaceAll(RegExp(r'[\x00-\x1f\x7f]'), '');
  if (base.isEmpty || base == '.' || base == '..') {
    return 'file';
  }
  return base;
}

String _formatCoreError(Object error) {
  if (error is CoreMethodException) {
    return error.message;
  }
  return error.toString();
}
