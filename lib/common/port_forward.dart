import 'dart:io';

import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

String stripHostBrackets(String host) {
  final trimmed = host.trim();
  if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
    return trimmed.substring(1, trimmed.length - 1);
  }
  return trimmed;
}

String? canonicalizeListenHost(String host) {
  final clean = stripHostBrackets(host);
  if (clean.isEmpty) {
    return localhost;
  }
  if (clean.contains('%')) {
    return null;
  }
  final parsed = InternetAddress.tryParse(clean);
  if (parsed == null) {
    return null;
  }
  return InternetAddress.fromRawAddress(parsed.rawAddress).address;
}

bool isValidListenHost(String host) => canonicalizeListenHost(host) != null;

bool isValidTargetHost(String host) {
  final clean = stripHostBrackets(host);
  if (clean.isEmpty || clean.length > 255) {
    return false;
  }
  if (RegExp(r'[\s%\x00-\x1f\x7f]').hasMatch(clean)) {
    return false;
  }
  if (clean.contains(':')) {
    final parsed = InternetAddress.tryParse(clean);
    return parsed?.type == InternetAddressType.IPv6;
  }
  return true;
}

bool isValidPort(int? port) => port != null && port >= 1 && port <= 65535;

String formatHostPort(String host, int port) {
  final clean = stripHostBrackets(host);
  final effectiveHost = clean.isEmpty ? localhost : clean;
  if (effectiveHost.contains(':')) {
    return '[$effectiveHost]:$port';
  }
  return '$effectiveHost:$port';
}

Set<String> _protocolsOf(PortForwardNetwork network) => switch (network) {
  PortForwardNetwork.tcp => const {'tcp'},
  PortForwardNetwork.udp => const {'udp'},
  PortForwardNetwork.tcpUdp => const {'tcp', 'udp'},
};

/// Returns the first enabled rule in [existing] whose listen address and
/// protocol overlap with [candidate], expanding `tcp+udp` to both protocols.
PortForward? findPortForwardConflict(
  PortForward candidate,
  Iterable<PortForward> existing,
) {
  if (!candidate.enable) {
    return null;
  }
  final listenIp = canonicalizeListenHost(candidate.listenHost);
  if (listenIp == null || !isValidPort(candidate.listenPort)) {
    return null;
  }
  final candidateAddr = formatHostPort(listenIp, candidate.listenPort);
  final candidateProtos = _protocolsOf(candidate.network);
  for (final other in existing) {
    if (other.id == candidate.id || !other.enable) {
      continue;
    }
    final otherIp = canonicalizeListenHost(other.listenHost);
    if (otherIp == null || !isValidPort(other.listenPort)) {
      continue;
    }
    final otherAddr = formatHostPort(otherIp, other.listenPort);
    if (otherAddr != candidateAddr) {
      continue;
    }
    if (_protocolsOf(other.network).intersection(candidateProtos).isNotEmpty) {
      return other;
    }
  }
  return null;
}
