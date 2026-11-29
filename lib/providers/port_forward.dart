import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'config.dart';
import 'core.dart';

part 'generated/port_forward.g.dart';

@immutable
class PortForwardStatusState {
  const PortForwardStatusState({
    this.snapshot = const PortForwardSnapshot(),
    this.syncing = false,
    this.error,
  });

  final PortForwardSnapshot snapshot;
  final bool syncing;
  final String? error;

  PortForwardStatus? statusFor(String id) {
    for (final item in snapshot.managed) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  int get listeningCount => snapshot.managed
      .where((item) => item.state == PortForwardState.listening)
      .length;

  PortForwardStatusState copyWith({
    PortForwardSnapshot? snapshot,
    bool? syncing,
    String? error,
    bool clearError = false,
  }) {
    return PortForwardStatusState(
      snapshot: snapshot ?? this.snapshot,
      syncing: syncing ?? this.syncing,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

@Riverpod(keepAlive: true)
class PortForwardStatusController extends _$PortForwardStatusController {
  final _syncScheduler = SerialTaskScheduler();
  var _generation = 0;
  var _refreshing = false;

  @override
  PortForwardStatusState build() => const PortForwardStatusState();

  Future<PortForwardSnapshot?> sync() {
    final gen = ++_generation;
    return _syncScheduler.run(() async {
      if (!ref.mounted) {
        return null;
      }
      if (ref.read(coreStatusProvider) != CoreStatus.connected) {
        return state.snapshot;
      }
      final safeMode = ref.read(safeModeProvider);
      final rules = safeMode
          ? const <PortForward>[]
          : ref.read(portForwardsProvider);
      state = state.copyWith(syncing: true, clearError: true);
      try {
        final snapshot = await ref
            .read(coreHandlerProvider)
            .syncPortForwards(rules);
        if (!ref.mounted || gen < _generation) {
          return snapshot;
        }
        state = state.copyWith(
          snapshot: snapshot,
          syncing: false,
          clearError: true,
        );
        return snapshot;
      } catch (error) {
        commonPrint.log(
          'tunnel.sync failed: $error',
          logLevel: coreFailureLogLevel(error),
        );
        if (ref.mounted && gen == _generation) {
          state = state.copyWith(
            syncing: false,
            error: error is CoreMethodException
                ? error.message
                : error.toString(),
          );
        }
        return null;
      }
    });
  }

  Future<PortForwardSnapshot?> refresh() async {
    if (_refreshing || ref.read(coreStatusProvider) != CoreStatus.connected) {
      return state.snapshot;
    }
    _refreshing = true;
    final gen = _generation;
    try {
      final snapshot = await ref
          .read(coreHandlerProvider)
          .getPortForwardStatus();
      if (!ref.mounted || gen != _generation) {
        return snapshot;
      }
      state = state.copyWith(snapshot: snapshot, clearError: true);
      return snapshot;
    } catch (error) {
      commonPrint.log(
        'tunnel.status failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
      return null;
    } finally {
      _refreshing = false;
    }
  }

  Future<PortForwardTestResult> testRule(PortForward rule) {
    return ref
        .read(coreHandlerProvider)
        .testPortForward(
          targetHost: rule.targetHost,
          targetPort: rule.targetPort,
          proxy: rule.proxy,
        );
  }
}
