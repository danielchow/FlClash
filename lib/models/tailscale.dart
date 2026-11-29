import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/tailscale.freezed.dart';
part 'generated/tailscale.g.dart';

const defaultTailscaleDropDir = '/storage/emulated/0/Download/FlClash-Taildrop';

const defaultTailscaleProps = TailscaleProps();

@freezed
abstract class TailscaleProps with _$TailscaleProps {
  const factory TailscaleProps({
    @Default(false) bool enable,
    @Default('') String authKey,
    @Default('') String controlUrl,
    @Default('flclash') String hostname,
    @Default(false) bool ephemeral,
    @Default([]) List<String> routes,
    @Default('') String exitNode,
    @Default(true) bool exitNodeAllowLanAccess,
    @Default(true) bool taildropEnable,
    @Default(defaultTailscaleDropDir) String dropDir,
  }) = _TailscaleProps;

  factory TailscaleProps.fromJson(Map<String, Object?> json) =>
      _$TailscalePropsFromJson(json);

  factory TailscaleProps.safeFromJson(Map<String, Object?>? json) {
    if (json == null) {
      return defaultTailscaleProps;
    }
    return decodeSalvaging('tailscale settings', json, TailscaleProps.fromJson);
  }
}

extension TailscalePropsExt on TailscaleProps {
  TailscaleProps setupOnly({required bool isDesktop}) => copyWith(
    exitNode: '',
    exitNodeAllowLanAccess: true,
    dropDir: isDesktop ? defaultTailscaleDropDir : dropDir,
  );
}

@freezed
abstract class TailscalePeer with _$TailscalePeer {
  const factory TailscalePeer({
    @Default('') String id,
    @Default('') @JsonKey(name: 'host-name') String hostName,
    @Default('') @JsonKey(name: 'dns-name') String dnsName,
    @Default('') String os,
    @Default([]) @JsonKey(name: 'tailscale-ips') List<String> tailscaleIps,
    @Default(false) bool online,
    @Default(false) bool active,
    @Default('') @JsonKey(name: 'cur-addr') String curAddr,
    @Default('') String relay,
    @Default('') @JsonKey(name: 'peer-relay') String peerRelay,
    @Default(0) @JsonKey(name: 'rx-bytes') int rxBytes,
    @Default(0) @JsonKey(name: 'tx-bytes') int txBytes,
    @JsonKey(name: 'last-seen') DateTime? lastSeen,
    @JsonKey(name: 'last-handshake') DateTime? lastHandshake,
    @Default(false) @JsonKey(name: 'exit-node') bool exitNode,
    @Default(false) @JsonKey(name: 'exit-node-option') bool exitNodeOption,
    @Default([]) @JsonKey(name: 'primary-routes') List<String> primaryRoutes,
    @Default([]) List<String> tags,
    @Default(false) @JsonKey(name: 'can-receive-files') bool canReceiveFiles,
    @Default('')
    @JsonKey(name: 'no-file-sharing-reason')
    String noFileSharingReason,
    @Default(false) bool expired,
    @JsonKey(name: 'key-expiry') DateTime? keyExpiry,
  }) = _TailscalePeer;

  factory TailscalePeer.fromJson(Map<String, Object?> json) =>
      _$TailscalePeerFromJson(json);
}

extension TailscalePeerExt on TailscalePeer {
  String get displayName {
    if (hostName.isNotEmpty) {
      return hostName;
    }
    if (dnsName.isNotEmpty) {
      return dnsName.split('.').first;
    }
    return primaryIp.isNotEmpty ? primaryIp : id;
  }

  String get primaryIp {
    for (final ip in tailscaleIps) {
      if (!ip.contains(':')) {
        return ip;
      }
    }
    return tailscaleIps.isNotEmpty ? tailscaleIps.first : '';
  }

  bool get isDirect => curAddr.isNotEmpty;
}

@freezed
abstract class TaildropTransfer with _$TaildropTransfer {
  const factory TaildropTransfer({
    @Default('') @JsonKey(name: 'transfer-id') String transferId,
    @Default(TaildropTransferDirection.receive)
    TaildropTransferDirection direction,
    @Default(TaildropTransferStatus.done) TaildropTransferStatus status,
    @Default('') @JsonKey(name: 'file-name') String fileName,
    @Default('') String path,
    @Default('') @JsonKey(name: 'peer-id') String peerId,
    @Default('') @JsonKey(name: 'peer-name') String peerName,
    @Default(0) @JsonKey(name: 'sent-bytes') int sentBytes,
    @Default(0) @JsonKey(name: 'total-bytes') int totalBytes,
    required DateTime time,
    @Default('') String error,
  }) = _TaildropTransfer;

  factory TaildropTransfer.fromJson(Map<String, Object?> json) =>
      _$TaildropTransferFromJson(json);
}

@freezed
abstract class TailscaleStatus with _$TailscaleStatus {
  const factory TailscaleStatus({
    @Default(false) bool configured,
    @Default('') @JsonKey(name: 'proxy-name') String proxyName,
    @Default('NotConfigured')
    @JsonKey(name: 'backend-state')
    String backendState,
    @Default('') @JsonKey(name: 'auth-url') String authUrl,
    @Default('') @JsonKey(name: 'tailnet-name') String tailnetName,
    @Default('') @JsonKey(name: 'magic-dns-suffix') String magicDnsSuffix,
    @Default(false) @JsonKey(name: 'magic-dns-enabled') bool magicDnsEnabled,
    @Default([]) List<String> health,
    TailscalePeer? self,
    @Default([]) List<TailscalePeer> peers,
    @Default('') @JsonKey(name: 'exit-node-id') String exitNodeId,
    @Default('') @JsonKey(name: 'drop-dir') String dropDir,
    @Default(false) @JsonKey(name: 'taildrop-enabled') bool taildropEnabled,
    @Default([])
    @JsonKey(name: 'recent-transfers')
    List<TaildropTransfer> recentTransfers,
  }) = _TailscaleStatus;

  factory TailscaleStatus.fromJson(Map<String, Object?> json) =>
      _$TailscaleStatusFromJson(json);
}

@freezed
abstract class TailscaleLoginResult with _$TailscaleLoginResult {
  const factory TailscaleLoginResult({
    @Default('') @JsonKey(name: 'auth-url') String authUrl,
  }) = _TailscaleLoginResult;

  factory TailscaleLoginResult.fromJson(Map<String, Object?> json) =>
      _$TailscaleLoginResultFromJson(json);
}

@freezed
abstract class TailscalePingResult with _$TailscalePingResult {
  const factory TailscalePingResult({
    @Default('') String ip,
    @Default('') @JsonKey(name: 'node-ip') String nodeIp,
    @Default('') @JsonKey(name: 'node-name') String nodeName,
    @Default(0) @JsonKey(name: 'latency-ms') double latencyMs,
    @Default(false) bool direct,
    @Default('') String endpoint,
    @Default(0) @JsonKey(name: 'derp-region-id') int derpRegionId,
    @Default('') @JsonKey(name: 'derp-region-code') String derpRegionCode,
    @Default('') @JsonKey(name: 'peer-relay') String peerRelay,
    @Default(0) @JsonKey(name: 'peer-api-port') int peerApiPort,
    @Default('') String err,
  }) = _TailscalePingResult;

  factory TailscalePingResult.fromJson(Map<String, Object?> json) =>
      _$TailscalePingResultFromJson(json);
}
