import 'dart:io';

import 'package:fl_clash/common/cidr.dart';
import 'package:fl_clash/models/models.dart';

const kTailscaleName = 'FLCLASH-TAILSCALE';

const kTailscaleDropDir = defaultTailscaleDropDir;

const _tailscaleBuiltinCidrs = ['100.64.0.0/10', 'fd7a:115c:a1e0::/48'];

bool isTailscaleDropDirValid(String value) {
  final path = value.trim();
  return path.isEmpty ||
      (path.startsWith('/') && !RegExp(r'[\x00-\x1f\x7f]').hasMatch(path));
}

String normalizeTailscaleDropDir(String value) {
  final path = value.trim();
  return path.isNotEmpty && isTailscaleDropDirValid(path)
      ? path
      : defaultTailscaleDropDir;
}

String tailscaleDropDir(TailscaleProps props) =>
    normalizeTailscaleDropDir(props.dropDir);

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
}) {
  if (!props.enable) return config;
  final proxies = <dynamic>[...?config['proxies'] as List?];
  proxies.removeWhere(
    (proxy) => proxy is Map && proxy['name'] == kTailscaleName,
  );
  final node = <String, dynamic>{
    'name': kTailscaleName,
    'type': 'tailscale',
    'hostname': props.hostname,
    'control-url': 'https://controlplane.tailscale.com',
    'state-dir': './tailscale',
    if (enableTaildrop) 'drop-dir': tailscaleDropDir(props),
    'ephemeral': props.ephemeral,
    'udp': true,
    'accept-routes': true,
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
