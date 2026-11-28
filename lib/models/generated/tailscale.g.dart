// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../tailscale.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TailscaleProps _$TailscalePropsFromJson(Map<String, dynamic> json) =>
    _TailscaleProps(
      enable: json['enable'] as bool? ?? false,
      authKey: json['authKey'] as String? ?? '',
      hostname: json['hostname'] as String? ?? 'flclash',
      ephemeral: json['ephemeral'] as bool? ?? false,
      routes:
          (json['routes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      dropDir: json['dropDir'] as String? ?? defaultTailscaleDropDir,
    );

Map<String, dynamic> _$TailscalePropsToJson(_TailscaleProps instance) =>
    <String, dynamic>{
      'enable': instance.enable,
      'authKey': instance.authKey,
      'hostname': instance.hostname,
      'ephemeral': instance.ephemeral,
      'routes': instance.routes,
      'dropDir': instance.dropDir,
    };
