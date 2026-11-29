// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../port_forward.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PortForwardStatusController)
final portForwardStatusControllerProvider =
    PortForwardStatusControllerProvider._();

final class PortForwardStatusControllerProvider
    extends
        $NotifierProvider<PortForwardStatusController, PortForwardStatusState> {
  PortForwardStatusControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'portForwardStatusControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$portForwardStatusControllerHash();

  @$internal
  @override
  PortForwardStatusController create() => PortForwardStatusController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PortForwardStatusState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PortForwardStatusState>(value),
    );
  }
}

String _$portForwardStatusControllerHash() =>
    r'1f1cdebd0866b2a6b305087b27a03ee211cb15f0';

abstract class _$PortForwardStatusController
    extends $Notifier<PortForwardStatusState> {
  PortForwardStatusState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<PortForwardStatusState, PortForwardStatusState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PortForwardStatusState, PortForwardStatusState>,
              PortForwardStatusState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
