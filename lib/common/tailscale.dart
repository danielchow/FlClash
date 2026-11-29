import 'dart:io';

import 'package:fl_clash/common/cidr.dart';
import 'package:fl_clash/common/function.dart';
import 'package:fl_clash/models/models.dart';
import 'package:path/path.dart' as p;

const kTailscaleName = 'FLCLASH-TAILSCALE';

const kTailscaleDropDir = defaultTailscaleDropDir;

const kDesktopTaildropStagingDir = './taildrop';

const kDefaultTailscaleControlUrl = 'https://controlplane.tailscale.com';

const _tailscaleBuiltinCidrs = ['100.64.0.0/10', 'fd7a:115c:a1e0::/48'];

final _windowsAbsPath = RegExp(r'^[A-Za-z]:[\\/]');

bool isTailscaleDropDirValid(String value, {bool? isWindows}) {
  final path = value.trim();
  if (path.isEmpty) {
    return true;
  }
  if (RegExp(r'[\x00-\x1f\x7f]').hasMatch(path)) {
    return false;
  }
  if (isWindows ?? Platform.isWindows) {
    return _windowsAbsPath.hasMatch(path);
  }
  return path.startsWith('/');
}

String normalizeTailscaleDropDir(String value, {bool? isWindows}) {
  final path = value.trim();
  return path.isNotEmpty && isTailscaleDropDirValid(path, isWindows: isWindows)
      ? path
      : defaultTailscaleDropDir;
}

String tailscaleDropDir(TailscaleProps props, {bool? isWindows}) =>
    normalizeTailscaleDropDir(props.dropDir, isWindows: isWindows);

String resolveDesktopTaildropDir(
  String configured,
  String defaultDesktopDir, {
  bool? isWindows,
}) {
  final trimmed = configured.trim();
  if (trimmed.isEmpty ||
      trimmed == defaultTailscaleDropDir ||
      !isTailscaleDropDirValid(trimmed, isWindows: isWindows)) {
    return defaultDesktopDir;
  }
  return trimmed;
}

bool isTailscaleControlUrlValid(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return true;
  }
  final uri = Uri.tryParse(trimmed);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

String normalizeTailscaleControlUrl(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty || !isTailscaleControlUrlValid(trimmed)) {
    return kDefaultTailscaleControlUrl;
  }
  return trimmed;
}

String? normalizeTailscaleRoute(String route) {
  final value = route.trim();
  if (value.isEmpty || value.contains('%')) {
    return null;
  }
  if (value.contains('/')) {
    return isCidr(value) ? value : null;
  }
  if (value.contains(':')) {
    final parsed = InternetAddress.tryParse(value);
    return parsed?.type == InternetAddressType.IPv6 ? '$value/128' : null;
  }
  final asCidr = '$value/32';
  return isCidr(asCidr) ? asCidr : null;
}

bool isTailscaleRouteValid(String route) =>
    normalizeTailscaleRoute(route) != null;

List<String> tailscaleIncludedCidrs(TailscaleProps props) {
  final cidrs = <String>{..._tailscaleBuiltinCidrs};
  for (final route in props.routes) {
    if (normalizeTailscaleRoute(route) case final normalized?) {
      cidrs.add(normalized);
    }
  }
  return cidrs.toList();
}

List<String> computeTailscaleVpnRoutes({
  required List<String> routeAddress,
  required List<String> excluded,
  required List<String> tailscaleCidrs,
}) {
  final effectiveExcluded = tailscaleCidrs.isEmpty
      ? excluded
      : subtractCidrs(excluded, tailscaleCidrs, wholeWhenEmpty: false);
  if (routeAddress.isEmpty && effectiveExcluded.isEmpty) {
    return const [];
  }
  final base = subtractCidrs(
    routeAddress,
    effectiveExcluded,
    wholeWhenEmpty: true,
  );
  if (tailscaleCidrs.isEmpty) {
    return base;
  }
  return subtractCidrs(
    [...base, ...tailscaleCidrs],
    const [],
    wholeWhenEmpty: false,
  );
}

List<String> mergeDesktopTunRouteAddresses(
  List<String> existing,
  List<String> tailscaleCidrs,
) {
  if (existing.isEmpty || tailscaleCidrs.isEmpty) {
    return existing;
  }
  final hasV4 = existing.any((cidr) => !cidr.contains(':'));
  final hasV6 = existing.any((cidr) => cidr.contains(':'));
  return {
    ...existing,
    for (final cidr in tailscaleCidrs)
      if ((cidr.contains(':') && hasV6) || (!cidr.contains(':') && hasV4)) cidr,
  }.toList();
}

List<String> buildTailscaleRules(TailscaleProps props) => [
  'IP-CIDR,100.64.0.0/10,$kTailscaleName,no-resolve',
  'IP-CIDR,100.100.100.100/32,$kTailscaleName,no-resolve',
  'IP-CIDR6,fd7a:115c:a1e0::/48,$kTailscaleName,no-resolve',
  'DOMAIN-SUFFIX,ts.net,$kTailscaleName',
  for (final route in props.routes)
    if (normalizeTailscaleRoute(route) case final normalized?)
      if (normalized.contains(':'))
        'IP-CIDR6,$normalized,$kTailscaleName,no-resolve'
      else
        'IP-CIDR,$normalized,$kTailscaleName,no-resolve',
];

Map<String, dynamic> applyTailscale(
  Map<String, dynamic> config,
  TailscaleProps props, {
  bool enableTaildrop = true,
  String? dropDirOverride,
}) {
  if (!props.enable) return config;
  final proxies = <dynamic>[...?config['proxies'] as List?];
  proxies.removeWhere(
    (proxy) => proxy is Map && proxy['name'] == kTailscaleName,
  );
  final exitNode = props.exitNode.trim();
  final useTaildrop = enableTaildrop && props.taildropEnable;
  final node = <String, dynamic>{
    'name': kTailscaleName,
    'type': 'tailscale',
    'hostname': props.hostname,
    'control-url': normalizeTailscaleControlUrl(props.controlUrl),
    'state-dir': './tailscale',
    if (useTaildrop) 'drop-dir': dropDirOverride ?? tailscaleDropDir(props),
    'ephemeral': props.ephemeral,
    'udp': true,
    'accept-routes': true,
    if (exitNode.isNotEmpty) 'exit-node': exitNode,
    'exit-node-allow-lan-access': props.exitNodeAllowLanAccess,
    if (props.authKey.isNotEmpty) 'auth-key': props.authKey,
  };
  proxies.add(node);
  config['proxies'] = proxies;
  final dns = Map<String, dynamic>.from(config['dns'] as Map? ?? {});
  final policy = Map<String, dynamic>.from(
    dns['nameserver-policy'] as Map? ?? {},
  )..remove('+.ts.net');
  dns['nameserver-policy'] = {
    '+.ts.net': 'tailscale://$kTailscaleName',
    ...policy,
  };
  final filters = List<String>.from(dns['fake-ip-filter'] as List? ?? []);
  switch ((dns['fake-ip-filter-mode'] as String? ?? 'blacklist')
      .toLowerCase()) {
    case 'blacklist':
      if (!filters.contains('+.ts.net')) filters.add('+.ts.net');
      dns['fake-ip-filter'] = filters;
    case 'rule':
      const rule = 'DOMAIN-SUFFIX,ts.net,real-ip';
      dns['fake-ip-filter'] = [
        rule,
        ...filters.where((filter) => filter != rule),
      ];
  }
  config['dns'] = dns;
  config['rules'] = [
    ...buildTailscaleRules(props),
    ...?config['rules'] as List?,
  ];
  return config;
}

typedef DrainedTaildropFile = ({
  String sourcePath,
  String destinationPath,
  String fileName,
  int size,
  DateTime modified,
});

/// Serializes moving exported Taildrop files from the Core-safe staging folder
/// into the user's chosen desktop destination directory.
class DesktopTaildropDrain {
  final _scheduler = SerialTaskScheduler();

  Future<List<DrainedTaildropFile>> drain({
    required String stagingDir,
    required String destinationDir,
  }) {
    return _scheduler.run(() async {
      final src = Directory(stagingDir);
      if (!await src.exists()) {
        return const [];
      }
      if (p.equals(
        p.normalize(p.absolute(stagingDir)),
        p.normalize(p.absolute(destinationDir)),
      )) {
        return const [];
      }
      final dest = Directory(destinationDir);
      await dest.create(recursive: true);
      if (p.equals(
        await src.resolveSymbolicLinks(),
        await dest.resolveSymbolicLinks(),
      )) {
        return const [];
      }

      final moved = <DrainedTaildropFile>[];
      await for (final entity in src.list(followLinks: false)) {
        if (entity is! File) {
          continue;
        }
        final name = p.basename(entity.path);
        if (name.startsWith('.') || name.endsWith('.partial')) {
          continue;
        }
        try {
          final stat = await entity.stat();
          if (stat.type != FileSystemEntityType.file) {
            continue;
          }
          final targetPath = await _nonClobberingDestination(
            destinationDir,
            name,
          );
          await _moveFile(entity, targetPath);
          moved.add((
            sourcePath: entity.path,
            destinationPath: targetPath,
            fileName: p.basename(targetPath),
            size: stat.size,
            modified: stat.modified.toUtc(),
          ));
        } catch (_) {
          continue;
        }
      }
      return moved;
    });
  }

  Future<String> _nonClobberingDestination(String dir, String name) async {
    final ext = p.extension(name);
    final stem = name.substring(0, name.length - ext.length);
    for (var i = 0; ; i++) {
      final candidate = i == 0
          ? p.join(dir, name)
          : p.join(dir, '$stem ($i)$ext');
      final type = await FileSystemEntity.type(candidate, followLinks: false);
      if (type == FileSystemEntityType.notFound) {
        return candidate;
      }
    }
  }

  Future<void> _moveFile(File source, String destinationPath) async {
    try {
      await source.rename(destinationPath);
    } on FileSystemException {
      await source.copy(destinationPath);
      await source.delete();
    }
  }
}
