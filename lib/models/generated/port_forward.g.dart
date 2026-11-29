// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../port_forward.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PortForward _$PortForwardFromJson(Map<String, dynamic> json) => _PortForward(
  id: json['id'] as String,
  name: json['name'] as String? ?? '',
  enable: json['enable'] as bool? ?? true,
  network:
      $enumDecodeNullable(_$PortForwardNetworkEnumMap, json['network']) ??
      PortForwardNetwork.tcp,
  listenHost: json['listen-host'] as String? ?? localhost,
  listenPort: (json['listen-port'] as num).toInt(),
  targetHost: json['target-host'] as String,
  targetPort: (json['target-port'] as num).toInt(),
  proxy: json['proxy'] as String? ?? '',
);

Map<String, dynamic> _$PortForwardToJson(_PortForward instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'enable': instance.enable,
      'network': _$PortForwardNetworkEnumMap[instance.network]!,
      'listen-host': instance.listenHost,
      'listen-port': instance.listenPort,
      'target-host': instance.targetHost,
      'target-port': instance.targetPort,
      'proxy': instance.proxy,
    };

const _$PortForwardNetworkEnumMap = {
  PortForwardNetwork.tcp: 'tcp',
  PortForwardNetwork.udp: 'udp',
  PortForwardNetwork.tcpUdp: 'tcp+udp',
};

_PortForwardStatus _$PortForwardStatusFromJson(Map<String, dynamic> json) =>
    _PortForwardStatus(
      id: json['id'] as String,
      state:
          $enumDecodeNullable(_$PortForwardStateEnumMap, json['state']) ??
          PortForwardState.stopped,
      boundAddress: json['bound-address'] as String? ?? '',
      error: json['error'] as String? ?? '',
      activeConnections: (json['active-connections'] as num?)?.toInt() ?? 0,
      totalConnections: (json['total-connections'] as num?)?.toInt() ?? 0,
      upload: (json['upload'] as num?)?.toInt() ?? 0,
      download: (json['download'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PortForwardStatusToJson(_PortForwardStatus instance) =>
    <String, dynamic>{
      'id': instance.id,
      'state': _$PortForwardStateEnumMap[instance.state]!,
      'bound-address': instance.boundAddress,
      'error': instance.error,
      'active-connections': instance.activeConnections,
      'total-connections': instance.totalConnections,
      'upload': instance.upload,
      'download': instance.download,
    };

const _$PortForwardStateEnumMap = {
  PortForwardState.listening: 'listening',
  PortForwardState.stopped: 'stopped',
  PortForwardState.disabled: 'disabled',
  PortForwardState.error: 'error',
};

_ProfileTunnelInfo _$ProfileTunnelInfoFromJson(Map<String, dynamic> json) =>
    _ProfileTunnelInfo(
      network:
          (json['network'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      address: json['address'] as String? ?? '',
      target: json['target'] as String? ?? '',
      proxy: json['proxy'] as String? ?? '',
    );

Map<String, dynamic> _$ProfileTunnelInfoToJson(_ProfileTunnelInfo instance) =>
    <String, dynamic>{
      'network': instance.network,
      'address': instance.address,
      'target': instance.target,
      'proxy': instance.proxy,
    };

_PortForwardSnapshot _$PortForwardSnapshotFromJson(
  Map<String, dynamic> json,
) => _PortForwardSnapshot(
  managed:
      (json['managed'] as List<dynamic>?)
          ?.map((e) => PortForwardStatus.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  profileTunnels:
      (json['profile-tunnels'] as List<dynamic>?)
          ?.map((e) => ProfileTunnelInfo.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  running: json['running'] as bool? ?? false,
);

Map<String, dynamic> _$PortForwardSnapshotToJson(
  _PortForwardSnapshot instance,
) => <String, dynamic>{
  'managed': instance.managed,
  'profile-tunnels': instance.profileTunnels,
  'running': instance.running,
};

_PortForwardTestResult _$PortForwardTestResultFromJson(
  Map<String, dynamic> json,
) => _PortForwardTestResult(
  ok: json['ok'] as bool? ?? false,
  latencyMs: (json['latency-ms'] as num?)?.toDouble() ?? 0,
  resolvedProxy: json['resolved-proxy'] as String? ?? '',
  error: json['error'] as String? ?? '',
);

Map<String, dynamic> _$PortForwardTestResultToJson(
  _PortForwardTestResult instance,
) => <String, dynamic>{
  'ok': instance.ok,
  'latency-ms': instance.latencyMs,
  'resolved-proxy': instance.resolvedProxy,
  'error': instance.error,
};
