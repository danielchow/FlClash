import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/port_forward.freezed.dart';
part 'generated/port_forward.g.dart';

@freezed
abstract class PortForward with _$PortForward {
  const factory PortForward({
    required String id,
    @Default('') String name,
    @Default(true) bool enable,
    @Default(PortForwardNetwork.tcp) PortForwardNetwork network,
    @Default(localhost) @JsonKey(name: 'listen-host') String listenHost,
    @JsonKey(name: 'listen-port') required int listenPort,
    @JsonKey(name: 'target-host') required String targetHost,
    @JsonKey(name: 'target-port') required int targetPort,
    @Default('') String proxy,
  }) = _PortForward;

  factory PortForward.fromJson(Map<String, Object?> json) =>
      _$PortForwardFromJson(json);
}

List<PortForward> portForwardsSafeFromJson(Object? raw) {
  if (raw is! List) {
    return const [];
  }
  final result = <PortForward>[];
  for (final item in raw) {
    if (item is! Map) {
      continue;
    }
    try {
      result.add(PortForward.fromJson(Map<String, Object?>.from(item)));
    } catch (_) {
      continue;
    }
  }
  return result;
}

extension PortForwardExt on PortForward {
  String get listenAddress => formatHostPort(listenHost, listenPort);

  String get targetAddress => formatHostPort(targetHost, targetPort);

  String get displayTitle =>
      name.trim().isNotEmpty ? name.trim() : '$listenAddress → $targetAddress';
}

@freezed
abstract class PortForwardStatus with _$PortForwardStatus {
  const factory PortForwardStatus({
    required String id,
    @Default(PortForwardState.stopped) PortForwardState state,
    @Default('') @JsonKey(name: 'bound-address') String boundAddress,
    @Default('') String error,
    @Default(0) @JsonKey(name: 'active-connections') int activeConnections,
    @Default(0) @JsonKey(name: 'total-connections') int totalConnections,
    @Default(0) int upload,
    @Default(0) int download,
  }) = _PortForwardStatus;

  factory PortForwardStatus.fromJson(Map<String, Object?> json) =>
      _$PortForwardStatusFromJson(json);
}

@freezed
abstract class ProfileTunnelInfo with _$ProfileTunnelInfo {
  const factory ProfileTunnelInfo({
    @Default([]) List<String> network,
    @Default('') String address,
    @Default('') String target,
    @Default('') String proxy,
  }) = _ProfileTunnelInfo;

  factory ProfileTunnelInfo.fromJson(Map<String, Object?> json) =>
      _$ProfileTunnelInfoFromJson(json);
}

@freezed
abstract class PortForwardSnapshot with _$PortForwardSnapshot {
  const factory PortForwardSnapshot({
    @Default([]) List<PortForwardStatus> managed,
    @Default([])
    @JsonKey(name: 'profile-tunnels')
    List<ProfileTunnelInfo> profileTunnels,
    @Default(false) bool running,
  }) = _PortForwardSnapshot;

  factory PortForwardSnapshot.fromJson(Map<String, Object?> json) =>
      _$PortForwardSnapshotFromJson(json);
}

@freezed
abstract class PortForwardTestResult with _$PortForwardTestResult {
  const factory PortForwardTestResult({
    @Default(false) bool ok,
    @Default(0) @JsonKey(name: 'latency-ms') double latencyMs,
    @Default('') @JsonKey(name: 'resolved-proxy') String resolvedProxy,
    @Default('') String error,
  }) = _PortForwardTestResult;

  factory PortForwardTestResult.fromJson(Map<String, Object?> json) =>
      _$PortForwardTestResultFromJson(json);
}
