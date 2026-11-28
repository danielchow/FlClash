import 'package:fl_clash/common/common.dart';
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
    @Default('flclash') String hostname,
    @Default(false) bool ephemeral,
    @Default([]) List<String> routes,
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
