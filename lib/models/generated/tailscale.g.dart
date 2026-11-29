// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../tailscale.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TailscaleProps _$TailscalePropsFromJson(Map<String, dynamic> json) =>
    _TailscaleProps(
      enable: json['enable'] as bool? ?? false,
      authKey: json['authKey'] as String? ?? '',
      controlUrl: json['controlUrl'] as String? ?? '',
      hostname: json['hostname'] as String? ?? 'flclash',
      ephemeral: json['ephemeral'] as bool? ?? false,
      routes:
          (json['routes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      exitNode: json['exitNode'] as String? ?? '',
      exitNodeAllowLanAccess: json['exitNodeAllowLanAccess'] as bool? ?? true,
      taildropEnable: json['taildropEnable'] as bool? ?? true,
      dropDir: json['dropDir'] as String? ?? defaultTailscaleDropDir,
    );

Map<String, dynamic> _$TailscalePropsToJson(_TailscaleProps instance) =>
    <String, dynamic>{
      'enable': instance.enable,
      'authKey': instance.authKey,
      'controlUrl': instance.controlUrl,
      'hostname': instance.hostname,
      'ephemeral': instance.ephemeral,
      'routes': instance.routes,
      'exitNode': instance.exitNode,
      'exitNodeAllowLanAccess': instance.exitNodeAllowLanAccess,
      'taildropEnable': instance.taildropEnable,
      'dropDir': instance.dropDir,
    };

_TailscalePeer _$TailscalePeerFromJson(Map<String, dynamic> json) =>
    _TailscalePeer(
      id: json['id'] as String? ?? '',
      hostName: json['host-name'] as String? ?? '',
      dnsName: json['dns-name'] as String? ?? '',
      os: json['os'] as String? ?? '',
      tailscaleIps:
          (json['tailscale-ips'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      online: json['online'] as bool? ?? false,
      active: json['active'] as bool? ?? false,
      curAddr: json['cur-addr'] as String? ?? '',
      relay: json['relay'] as String? ?? '',
      peerRelay: json['peer-relay'] as String? ?? '',
      rxBytes: (json['rx-bytes'] as num?)?.toInt() ?? 0,
      txBytes: (json['tx-bytes'] as num?)?.toInt() ?? 0,
      lastSeen: json['last-seen'] == null
          ? null
          : DateTime.parse(json['last-seen'] as String),
      lastHandshake: json['last-handshake'] == null
          ? null
          : DateTime.parse(json['last-handshake'] as String),
      exitNode: json['exit-node'] as bool? ?? false,
      exitNodeOption: json['exit-node-option'] as bool? ?? false,
      primaryRoutes:
          (json['primary-routes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
      canReceiveFiles: json['can-receive-files'] as bool? ?? false,
      noFileSharingReason: json['no-file-sharing-reason'] as String? ?? '',
      expired: json['expired'] as bool? ?? false,
      keyExpiry: json['key-expiry'] == null
          ? null
          : DateTime.parse(json['key-expiry'] as String),
    );

Map<String, dynamic> _$TailscalePeerToJson(_TailscalePeer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'host-name': instance.hostName,
      'dns-name': instance.dnsName,
      'os': instance.os,
      'tailscale-ips': instance.tailscaleIps,
      'online': instance.online,
      'active': instance.active,
      'cur-addr': instance.curAddr,
      'relay': instance.relay,
      'peer-relay': instance.peerRelay,
      'rx-bytes': instance.rxBytes,
      'tx-bytes': instance.txBytes,
      'last-seen': instance.lastSeen?.toIso8601String(),
      'last-handshake': instance.lastHandshake?.toIso8601String(),
      'exit-node': instance.exitNode,
      'exit-node-option': instance.exitNodeOption,
      'primary-routes': instance.primaryRoutes,
      'tags': instance.tags,
      'can-receive-files': instance.canReceiveFiles,
      'no-file-sharing-reason': instance.noFileSharingReason,
      'expired': instance.expired,
      'key-expiry': instance.keyExpiry?.toIso8601String(),
    };

_TaildropTransfer _$TaildropTransferFromJson(Map<String, dynamic> json) =>
    _TaildropTransfer(
      transferId: json['transfer-id'] as String? ?? '',
      direction:
          $enumDecodeNullable(
            _$TaildropTransferDirectionEnumMap,
            json['direction'],
          ) ??
          TaildropTransferDirection.receive,
      status:
          $enumDecodeNullable(
            _$TaildropTransferStatusEnumMap,
            json['status'],
          ) ??
          TaildropTransferStatus.done,
      fileName: json['file-name'] as String? ?? '',
      path: json['path'] as String? ?? '',
      peerId: json['peer-id'] as String? ?? '',
      peerName: json['peer-name'] as String? ?? '',
      sentBytes: (json['sent-bytes'] as num?)?.toInt() ?? 0,
      totalBytes: (json['total-bytes'] as num?)?.toInt() ?? 0,
      time: DateTime.parse(json['time'] as String),
      error: json['error'] as String? ?? '',
    );

Map<String, dynamic> _$TaildropTransferToJson(_TaildropTransfer instance) =>
    <String, dynamic>{
      'transfer-id': instance.transferId,
      'direction': _$TaildropTransferDirectionEnumMap[instance.direction]!,
      'status': _$TaildropTransferStatusEnumMap[instance.status]!,
      'file-name': instance.fileName,
      'path': instance.path,
      'peer-id': instance.peerId,
      'peer-name': instance.peerName,
      'sent-bytes': instance.sentBytes,
      'total-bytes': instance.totalBytes,
      'time': instance.time.toIso8601String(),
      'error': instance.error,
    };

const _$TaildropTransferDirectionEnumMap = {
  TaildropTransferDirection.send: 'send',
  TaildropTransferDirection.receive: 'receive',
};

const _$TaildropTransferStatusEnumMap = {
  TaildropTransferStatus.sending: 'sending',
  TaildropTransferStatus.done: 'done',
  TaildropTransferStatus.failed: 'failed',
  TaildropTransferStatus.cancelled: 'cancelled',
};

_TailscaleStatus _$TailscaleStatusFromJson(Map<String, dynamic> json) =>
    _TailscaleStatus(
      configured: json['configured'] as bool? ?? false,
      proxyName: json['proxy-name'] as String? ?? '',
      backendState: json['backend-state'] as String? ?? 'NotConfigured',
      authUrl: json['auth-url'] as String? ?? '',
      tailnetName: json['tailnet-name'] as String? ?? '',
      magicDnsSuffix: json['magic-dns-suffix'] as String? ?? '',
      magicDnsEnabled: json['magic-dns-enabled'] as bool? ?? false,
      health:
          (json['health'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      self: json['self'] == null
          ? null
          : TailscalePeer.fromJson(json['self'] as Map<String, dynamic>),
      peers:
          (json['peers'] as List<dynamic>?)
              ?.map((e) => TailscalePeer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      exitNodeId: json['exit-node-id'] as String? ?? '',
      dropDir: json['drop-dir'] as String? ?? '',
      taildropEnabled: json['taildrop-enabled'] as bool? ?? false,
      recentTransfers:
          (json['recent-transfers'] as List<dynamic>?)
              ?.map((e) => TaildropTransfer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TailscaleStatusToJson(_TailscaleStatus instance) =>
    <String, dynamic>{
      'configured': instance.configured,
      'proxy-name': instance.proxyName,
      'backend-state': instance.backendState,
      'auth-url': instance.authUrl,
      'tailnet-name': instance.tailnetName,
      'magic-dns-suffix': instance.magicDnsSuffix,
      'magic-dns-enabled': instance.magicDnsEnabled,
      'health': instance.health,
      'self': instance.self,
      'peers': instance.peers,
      'exit-node-id': instance.exitNodeId,
      'drop-dir': instance.dropDir,
      'taildrop-enabled': instance.taildropEnabled,
      'recent-transfers': instance.recentTransfers,
    };

_TailscaleLoginResult _$TailscaleLoginResultFromJson(
  Map<String, dynamic> json,
) => _TailscaleLoginResult(authUrl: json['auth-url'] as String? ?? '');

Map<String, dynamic> _$TailscaleLoginResultToJson(
  _TailscaleLoginResult instance,
) => <String, dynamic>{'auth-url': instance.authUrl};

_TailscalePingResult _$TailscalePingResultFromJson(Map<String, dynamic> json) =>
    _TailscalePingResult(
      ip: json['ip'] as String? ?? '',
      nodeIp: json['node-ip'] as String? ?? '',
      nodeName: json['node-name'] as String? ?? '',
      latencyMs: (json['latency-ms'] as num?)?.toDouble() ?? 0,
      direct: json['direct'] as bool? ?? false,
      endpoint: json['endpoint'] as String? ?? '',
      derpRegionId: (json['derp-region-id'] as num?)?.toInt() ?? 0,
      derpRegionCode: json['derp-region-code'] as String? ?? '',
      peerRelay: json['peer-relay'] as String? ?? '',
      peerApiPort: (json['peer-api-port'] as num?)?.toInt() ?? 0,
      err: json['err'] as String? ?? '',
    );

Map<String, dynamic> _$TailscalePingResultToJson(
  _TailscalePingResult instance,
) => <String, dynamic>{
  'ip': instance.ip,
  'node-ip': instance.nodeIp,
  'node-name': instance.nodeName,
  'latency-ms': instance.latencyMs,
  'direct': instance.direct,
  'endpoint': instance.endpoint,
  'derp-region-id': instance.derpRegionId,
  'derp-region-code': instance.derpRegionCode,
  'peer-relay': instance.peerRelay,
  'peer-api-port': instance.peerApiPort,
  'err': instance.err,
};
