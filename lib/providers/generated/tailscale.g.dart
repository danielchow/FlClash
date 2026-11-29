// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../tailscale.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TailscaleMesh)
final tailscaleMeshProvider = TailscaleMeshProvider._();

final class TailscaleMeshProvider
    extends $NotifierProvider<TailscaleMesh, TailscaleMeshState> {
  TailscaleMeshProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tailscaleMeshProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tailscaleMeshHash();

  @$internal
  @override
  TailscaleMesh create() => TailscaleMesh();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TailscaleMeshState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TailscaleMeshState>(value),
    );
  }
}

String _$tailscaleMeshHash() => r'605c5f3d4d04537b86a6a5855e13baa8e0294f95';

abstract class _$TailscaleMesh extends $Notifier<TailscaleMeshState> {
  TailscaleMeshState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TailscaleMeshState, TailscaleMeshState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TailscaleMeshState, TailscaleMeshState>,
              TailscaleMeshState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(TailscalePeerPings)
final tailscalePeerPingsProvider = TailscalePeerPingsProvider._();

final class TailscalePeerPingsProvider
    extends $NotifierProvider<TailscalePeerPings, TailscalePeerPingsState> {
  TailscalePeerPingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tailscalePeerPingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tailscalePeerPingsHash();

  @$internal
  @override
  TailscalePeerPings create() => TailscalePeerPings();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TailscalePeerPingsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TailscalePeerPingsState>(value),
    );
  }
}

String _$tailscalePeerPingsHash() =>
    r'1eb9d95d26359b78388397de5537914140605fac';

abstract class _$TailscalePeerPings extends $Notifier<TailscalePeerPingsState> {
  TailscalePeerPingsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<TailscalePeerPingsState, TailscalePeerPingsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TailscalePeerPingsState, TailscalePeerPingsState>,
              TailscalePeerPingsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(TaildropTransfers)
final taildropTransfersProvider = TaildropTransfersProvider._();

final class TaildropTransfersProvider
    extends $NotifierProvider<TaildropTransfers, List<TaildropTransfer>> {
  TaildropTransfersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taildropTransfersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taildropTransfersHash();

  @$internal
  @override
  TaildropTransfers create() => TaildropTransfers();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TaildropTransfer> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TaildropTransfer>>(value),
    );
  }
}

String _$taildropTransfersHash() => r'2c33cd0f130088c85615014c9563a260fccccbde';

abstract class _$TaildropTransfers extends $Notifier<List<TaildropTransfer>> {
  List<TaildropTransfer> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<List<TaildropTransfer>, List<TaildropTransfer>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<TaildropTransfer>, List<TaildropTransfer>>,
              List<TaildropTransfer>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
