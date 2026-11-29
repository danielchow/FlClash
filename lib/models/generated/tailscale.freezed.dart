// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../tailscale.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TailscaleProps {

 bool get enable; String get authKey; String get controlUrl; String get hostname; bool get ephemeral; List<String> get routes; String get exitNode; bool get exitNodeAllowLanAccess; bool get taildropEnable; String get dropDir;
/// Create a copy of TailscaleProps
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TailscalePropsCopyWith<TailscaleProps> get copyWith => _$TailscalePropsCopyWithImpl<TailscaleProps>(this as TailscaleProps, _$identity);

  /// Serializes this TailscaleProps to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TailscaleProps;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TailscaleProps&&(identical(other.enable, _this.enable) || other.enable == _this.enable)&&(identical(other.authKey, _this.authKey) || other.authKey == _this.authKey)&&(identical(other.controlUrl, _this.controlUrl) || other.controlUrl == _this.controlUrl)&&(identical(other.hostname, _this.hostname) || other.hostname == _this.hostname)&&(identical(other.ephemeral, _this.ephemeral) || other.ephemeral == _this.ephemeral)&&const DeepCollectionEquality().equals(other.routes, _this.routes)&&(identical(other.exitNode, _this.exitNode) || other.exitNode == _this.exitNode)&&(identical(other.exitNodeAllowLanAccess, _this.exitNodeAllowLanAccess) || other.exitNodeAllowLanAccess == _this.exitNodeAllowLanAccess)&&(identical(other.taildropEnable, _this.taildropEnable) || other.taildropEnable == _this.taildropEnable)&&(identical(other.dropDir, _this.dropDir) || other.dropDir == _this.dropDir));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TailscaleProps;
  return Object.hash(runtimeType,_this.enable,_this.authKey,_this.controlUrl,_this.hostname,_this.ephemeral,const DeepCollectionEquality().hash(_this.routes),_this.exitNode,_this.exitNodeAllowLanAccess,_this.taildropEnable,_this.dropDir);
}

@override
String toString() {
  final _this = this as TailscaleProps;
  return 'TailscaleProps(enable: ${_this.enable}, authKey: ${_this.authKey}, controlUrl: ${_this.controlUrl}, hostname: ${_this.hostname}, ephemeral: ${_this.ephemeral}, routes: ${_this.routes}, exitNode: ${_this.exitNode}, exitNodeAllowLanAccess: ${_this.exitNodeAllowLanAccess}, taildropEnable: ${_this.taildropEnable}, dropDir: ${_this.dropDir})';
}


}

/// @nodoc
abstract mixin class $TailscalePropsCopyWith<$Res>  {
  factory $TailscalePropsCopyWith(TailscaleProps value, $Res Function(TailscaleProps) _then) = _$TailscalePropsCopyWithImpl;
@useResult
$Res call({
 bool enable, String authKey, String controlUrl, String hostname, bool ephemeral, List<String> routes, String exitNode, bool exitNodeAllowLanAccess, bool taildropEnable, String dropDir
});




}
/// @nodoc
class _$TailscalePropsCopyWithImpl<$Res>
    implements $TailscalePropsCopyWith<$Res> {
  _$TailscalePropsCopyWithImpl(this._self, this._then);

  final TailscaleProps _self;
  final $Res Function(TailscaleProps) _then;

/// Create a copy of TailscaleProps
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enable = null,Object? authKey = null,Object? controlUrl = null,Object? hostname = null,Object? ephemeral = null,Object? routes = null,Object? exitNode = null,Object? exitNodeAllowLanAccess = null,Object? taildropEnable = null,Object? dropDir = null,}) {
  return _then(TailscaleProps(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,authKey: null == authKey ? _self.authKey : authKey // ignore: cast_nullable_to_non_nullable
as String,controlUrl: null == controlUrl ? _self.controlUrl : controlUrl // ignore: cast_nullable_to_non_nullable
as String,hostname: null == hostname ? _self.hostname : hostname // ignore: cast_nullable_to_non_nullable
as String,ephemeral: null == ephemeral ? _self.ephemeral : ephemeral // ignore: cast_nullable_to_non_nullable
as bool,routes: null == routes ? _self.routes : routes // ignore: cast_nullable_to_non_nullable
as List<String>,exitNode: null == exitNode ? _self.exitNode : exitNode // ignore: cast_nullable_to_non_nullable
as String,exitNodeAllowLanAccess: null == exitNodeAllowLanAccess ? _self.exitNodeAllowLanAccess : exitNodeAllowLanAccess // ignore: cast_nullable_to_non_nullable
as bool,taildropEnable: null == taildropEnable ? _self.taildropEnable : taildropEnable // ignore: cast_nullable_to_non_nullable
as bool,dropDir: null == dropDir ? _self.dropDir : dropDir // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TailscaleProps].
extension TailscalePropsPatterns on TailscaleProps {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TailscaleProps value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TailscaleProps() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TailscaleProps value)  $default,){
final _that = this;
switch (_that) {
case _TailscaleProps():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TailscaleProps value)?  $default,){
final _that = this;
switch (_that) {
case _TailscaleProps() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enable,  String authKey,  String controlUrl,  String hostname,  bool ephemeral,  List<String> routes,  String exitNode,  bool exitNodeAllowLanAccess,  bool taildropEnable,  String dropDir)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TailscaleProps() when $default != null:
return $default(_that.enable,_that.authKey,_that.controlUrl,_that.hostname,_that.ephemeral,_that.routes,_that.exitNode,_that.exitNodeAllowLanAccess,_that.taildropEnable,_that.dropDir);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enable,  String authKey,  String controlUrl,  String hostname,  bool ephemeral,  List<String> routes,  String exitNode,  bool exitNodeAllowLanAccess,  bool taildropEnable,  String dropDir)  $default,) {final _that = this;
switch (_that) {
case _TailscaleProps():
return $default(_that.enable,_that.authKey,_that.controlUrl,_that.hostname,_that.ephemeral,_that.routes,_that.exitNode,_that.exitNodeAllowLanAccess,_that.taildropEnable,_that.dropDir);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enable,  String authKey,  String controlUrl,  String hostname,  bool ephemeral,  List<String> routes,  String exitNode,  bool exitNodeAllowLanAccess,  bool taildropEnable,  String dropDir)?  $default,) {final _that = this;
switch (_that) {
case _TailscaleProps() when $default != null:
return $default(_that.enable,_that.authKey,_that.controlUrl,_that.hostname,_that.ephemeral,_that.routes,_that.exitNode,_that.exitNodeAllowLanAccess,_that.taildropEnable,_that.dropDir);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TailscaleProps implements TailscaleProps {
  const _TailscaleProps({this.enable = false, this.authKey = '', this.controlUrl = '', this.hostname = 'flclash', this.ephemeral = false,  List<String> routes = const [], this.exitNode = '', this.exitNodeAllowLanAccess = true, this.taildropEnable = true, this.dropDir = defaultTailscaleDropDir}): _routes = routes;
  factory _TailscaleProps.fromJson(Map<String, dynamic> json) => _$TailscalePropsFromJson(json);

@override@JsonKey() final  bool enable;
@override@JsonKey() final  String authKey;
@override@JsonKey() final  String controlUrl;
@override@JsonKey() final  String hostname;
@override@JsonKey() final  bool ephemeral;
 final  List<String> _routes;
@override@JsonKey() List<String> get routes {
  if (_routes is EqualUnmodifiableListView) return _routes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_routes);
}

@override@JsonKey() final  String exitNode;
@override@JsonKey() final  bool exitNodeAllowLanAccess;
@override@JsonKey() final  bool taildropEnable;
@override@JsonKey() final  String dropDir;

/// Create a copy of TailscaleProps
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TailscalePropsCopyWith<_TailscaleProps> get copyWith => __$TailscalePropsCopyWithImpl<_TailscaleProps>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TailscalePropsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TailscaleProps&&(identical(other.enable, enable) || other.enable == enable)&&(identical(other.authKey, authKey) || other.authKey == authKey)&&(identical(other.controlUrl, controlUrl) || other.controlUrl == controlUrl)&&(identical(other.hostname, hostname) || other.hostname == hostname)&&(identical(other.ephemeral, ephemeral) || other.ephemeral == ephemeral)&&const DeepCollectionEquality().equals(other.routes, _routes)&&(identical(other.exitNode, exitNode) || other.exitNode == exitNode)&&(identical(other.exitNodeAllowLanAccess, exitNodeAllowLanAccess) || other.exitNodeAllowLanAccess == exitNodeAllowLanAccess)&&(identical(other.taildropEnable, taildropEnable) || other.taildropEnable == taildropEnable)&&(identical(other.dropDir, dropDir) || other.dropDir == dropDir));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enable,authKey,controlUrl,hostname,ephemeral,const DeepCollectionEquality().hash(_routes),exitNode,exitNodeAllowLanAccess,taildropEnable,dropDir);
}

@override
String toString() {
    return 'TailscaleProps(enable: $enable, authKey: $authKey, controlUrl: $controlUrl, hostname: $hostname, ephemeral: $ephemeral, routes: $routes, exitNode: $exitNode, exitNodeAllowLanAccess: $exitNodeAllowLanAccess, taildropEnable: $taildropEnable, dropDir: $dropDir)';
}


}

/// @nodoc
abstract mixin class _$TailscalePropsCopyWith<$Res> implements $TailscalePropsCopyWith<$Res> {
  factory _$TailscalePropsCopyWith(_TailscaleProps value, $Res Function(_TailscaleProps) _then) = __$TailscalePropsCopyWithImpl;
@override @useResult
$Res call({
 bool enable, String authKey, String controlUrl, String hostname, bool ephemeral, List<String> routes, String exitNode, bool exitNodeAllowLanAccess, bool taildropEnable, String dropDir
});




}
/// @nodoc
class __$TailscalePropsCopyWithImpl<$Res>
    implements _$TailscalePropsCopyWith<$Res> {
  __$TailscalePropsCopyWithImpl(this._self, this._then);

  final _TailscaleProps _self;
  final $Res Function(_TailscaleProps) _then;

/// Create a copy of TailscaleProps
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enable = null,Object? authKey = null,Object? controlUrl = null,Object? hostname = null,Object? ephemeral = null,Object? routes = null,Object? exitNode = null,Object? exitNodeAllowLanAccess = null,Object? taildropEnable = null,Object? dropDir = null,}) {
  return _then(_TailscaleProps(
enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,authKey: null == authKey ? _self.authKey : authKey // ignore: cast_nullable_to_non_nullable
as String,controlUrl: null == controlUrl ? _self.controlUrl : controlUrl // ignore: cast_nullable_to_non_nullable
as String,hostname: null == hostname ? _self.hostname : hostname // ignore: cast_nullable_to_non_nullable
as String,ephemeral: null == ephemeral ? _self.ephemeral : ephemeral // ignore: cast_nullable_to_non_nullable
as bool,routes: null == routes ? _self._routes : routes // ignore: cast_nullable_to_non_nullable
as List<String>,exitNode: null == exitNode ? _self.exitNode : exitNode // ignore: cast_nullable_to_non_nullable
as String,exitNodeAllowLanAccess: null == exitNodeAllowLanAccess ? _self.exitNodeAllowLanAccess : exitNodeAllowLanAccess // ignore: cast_nullable_to_non_nullable
as bool,taildropEnable: null == taildropEnable ? _self.taildropEnable : taildropEnable // ignore: cast_nullable_to_non_nullable
as bool,dropDir: null == dropDir ? _self.dropDir : dropDir // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TailscalePeer {

 String get id;@JsonKey(name: 'host-name') String get hostName;@JsonKey(name: 'dns-name') String get dnsName; String get os;@JsonKey(name: 'tailscale-ips') List<String> get tailscaleIps; bool get online; bool get active;@JsonKey(name: 'cur-addr') String get curAddr; String get relay;@JsonKey(name: 'peer-relay') String get peerRelay;@JsonKey(name: 'rx-bytes') int get rxBytes;@JsonKey(name: 'tx-bytes') int get txBytes;@JsonKey(name: 'last-seen') DateTime? get lastSeen;@JsonKey(name: 'last-handshake') DateTime? get lastHandshake;@JsonKey(name: 'exit-node') bool get exitNode;@JsonKey(name: 'exit-node-option') bool get exitNodeOption;@JsonKey(name: 'primary-routes') List<String> get primaryRoutes; List<String> get tags;@JsonKey(name: 'can-receive-files') bool get canReceiveFiles;@JsonKey(name: 'no-file-sharing-reason') String get noFileSharingReason; bool get expired;@JsonKey(name: 'key-expiry') DateTime? get keyExpiry;
/// Create a copy of TailscalePeer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TailscalePeerCopyWith<TailscalePeer> get copyWith => _$TailscalePeerCopyWithImpl<TailscalePeer>(this as TailscalePeer, _$identity);

  /// Serializes this TailscalePeer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TailscalePeer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TailscalePeer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.hostName, _this.hostName) || other.hostName == _this.hostName)&&(identical(other.dnsName, _this.dnsName) || other.dnsName == _this.dnsName)&&(identical(other.os, _this.os) || other.os == _this.os)&&const DeepCollectionEquality().equals(other.tailscaleIps, _this.tailscaleIps)&&(identical(other.online, _this.online) || other.online == _this.online)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.curAddr, _this.curAddr) || other.curAddr == _this.curAddr)&&(identical(other.relay, _this.relay) || other.relay == _this.relay)&&(identical(other.peerRelay, _this.peerRelay) || other.peerRelay == _this.peerRelay)&&(identical(other.rxBytes, _this.rxBytes) || other.rxBytes == _this.rxBytes)&&(identical(other.txBytes, _this.txBytes) || other.txBytes == _this.txBytes)&&(identical(other.lastSeen, _this.lastSeen) || other.lastSeen == _this.lastSeen)&&(identical(other.lastHandshake, _this.lastHandshake) || other.lastHandshake == _this.lastHandshake)&&(identical(other.exitNode, _this.exitNode) || other.exitNode == _this.exitNode)&&(identical(other.exitNodeOption, _this.exitNodeOption) || other.exitNodeOption == _this.exitNodeOption)&&const DeepCollectionEquality().equals(other.primaryRoutes, _this.primaryRoutes)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.canReceiveFiles, _this.canReceiveFiles) || other.canReceiveFiles == _this.canReceiveFiles)&&(identical(other.noFileSharingReason, _this.noFileSharingReason) || other.noFileSharingReason == _this.noFileSharingReason)&&(identical(other.expired, _this.expired) || other.expired == _this.expired)&&(identical(other.keyExpiry, _this.keyExpiry) || other.keyExpiry == _this.keyExpiry));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TailscalePeer;
  return Object.hashAll([runtimeType,_this.id,_this.hostName,_this.dnsName,_this.os,const DeepCollectionEquality().hash(_this.tailscaleIps),_this.online,_this.active,_this.curAddr,_this.relay,_this.peerRelay,_this.rxBytes,_this.txBytes,_this.lastSeen,_this.lastHandshake,_this.exitNode,_this.exitNodeOption,const DeepCollectionEquality().hash(_this.primaryRoutes),const DeepCollectionEquality().hash(_this.tags),_this.canReceiveFiles,_this.noFileSharingReason,_this.expired,_this.keyExpiry]);
}

@override
String toString() {
  final _this = this as TailscalePeer;
  return 'TailscalePeer(id: ${_this.id}, hostName: ${_this.hostName}, dnsName: ${_this.dnsName}, os: ${_this.os}, tailscaleIps: ${_this.tailscaleIps}, online: ${_this.online}, active: ${_this.active}, curAddr: ${_this.curAddr}, relay: ${_this.relay}, peerRelay: ${_this.peerRelay}, rxBytes: ${_this.rxBytes}, txBytes: ${_this.txBytes}, lastSeen: ${_this.lastSeen}, lastHandshake: ${_this.lastHandshake}, exitNode: ${_this.exitNode}, exitNodeOption: ${_this.exitNodeOption}, primaryRoutes: ${_this.primaryRoutes}, tags: ${_this.tags}, canReceiveFiles: ${_this.canReceiveFiles}, noFileSharingReason: ${_this.noFileSharingReason}, expired: ${_this.expired}, keyExpiry: ${_this.keyExpiry})';
}


}

/// @nodoc
abstract mixin class $TailscalePeerCopyWith<$Res>  {
  factory $TailscalePeerCopyWith(TailscalePeer value, $Res Function(TailscalePeer) _then) = _$TailscalePeerCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'host-name') String hostName,@JsonKey(name: 'dns-name') String dnsName, String os,@JsonKey(name: 'tailscale-ips') List<String> tailscaleIps, bool online, bool active,@JsonKey(name: 'cur-addr') String curAddr, String relay,@JsonKey(name: 'peer-relay') String peerRelay,@JsonKey(name: 'rx-bytes') int rxBytes,@JsonKey(name: 'tx-bytes') int txBytes,@JsonKey(name: 'last-seen') DateTime? lastSeen,@JsonKey(name: 'last-handshake') DateTime? lastHandshake,@JsonKey(name: 'exit-node') bool exitNode,@JsonKey(name: 'exit-node-option') bool exitNodeOption,@JsonKey(name: 'primary-routes') List<String> primaryRoutes, List<String> tags,@JsonKey(name: 'can-receive-files') bool canReceiveFiles,@JsonKey(name: 'no-file-sharing-reason') String noFileSharingReason, bool expired,@JsonKey(name: 'key-expiry') DateTime? keyExpiry
});




}
/// @nodoc
class _$TailscalePeerCopyWithImpl<$Res>
    implements $TailscalePeerCopyWith<$Res> {
  _$TailscalePeerCopyWithImpl(this._self, this._then);

  final TailscalePeer _self;
  final $Res Function(TailscalePeer) _then;

/// Create a copy of TailscalePeer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? hostName = null,Object? dnsName = null,Object? os = null,Object? tailscaleIps = null,Object? online = null,Object? active = null,Object? curAddr = null,Object? relay = null,Object? peerRelay = null,Object? rxBytes = null,Object? txBytes = null,Object? lastSeen = freezed,Object? lastHandshake = freezed,Object? exitNode = null,Object? exitNodeOption = null,Object? primaryRoutes = null,Object? tags = null,Object? canReceiveFiles = null,Object? noFileSharingReason = null,Object? expired = null,Object? keyExpiry = freezed,}) {
  return _then(TailscalePeer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,dnsName: null == dnsName ? _self.dnsName : dnsName // ignore: cast_nullable_to_non_nullable
as String,os: null == os ? _self.os : os // ignore: cast_nullable_to_non_nullable
as String,tailscaleIps: null == tailscaleIps ? _self.tailscaleIps : tailscaleIps // ignore: cast_nullable_to_non_nullable
as List<String>,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,curAddr: null == curAddr ? _self.curAddr : curAddr // ignore: cast_nullable_to_non_nullable
as String,relay: null == relay ? _self.relay : relay // ignore: cast_nullable_to_non_nullable
as String,peerRelay: null == peerRelay ? _self.peerRelay : peerRelay // ignore: cast_nullable_to_non_nullable
as String,rxBytes: null == rxBytes ? _self.rxBytes : rxBytes // ignore: cast_nullable_to_non_nullable
as int,txBytes: null == txBytes ? _self.txBytes : txBytes // ignore: cast_nullable_to_non_nullable
as int,lastSeen: freezed == lastSeen ? _self.lastSeen : lastSeen // ignore: cast_nullable_to_non_nullable
as DateTime?,lastHandshake: freezed == lastHandshake ? _self.lastHandshake : lastHandshake // ignore: cast_nullable_to_non_nullable
as DateTime?,exitNode: null == exitNode ? _self.exitNode : exitNode // ignore: cast_nullable_to_non_nullable
as bool,exitNodeOption: null == exitNodeOption ? _self.exitNodeOption : exitNodeOption // ignore: cast_nullable_to_non_nullable
as bool,primaryRoutes: null == primaryRoutes ? _self.primaryRoutes : primaryRoutes // ignore: cast_nullable_to_non_nullable
as List<String>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,canReceiveFiles: null == canReceiveFiles ? _self.canReceiveFiles : canReceiveFiles // ignore: cast_nullable_to_non_nullable
as bool,noFileSharingReason: null == noFileSharingReason ? _self.noFileSharingReason : noFileSharingReason // ignore: cast_nullable_to_non_nullable
as String,expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,keyExpiry: freezed == keyExpiry ? _self.keyExpiry : keyExpiry // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TailscalePeer].
extension TailscalePeerPatterns on TailscalePeer {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TailscalePeer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TailscalePeer() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TailscalePeer value)  $default,){
final _that = this;
switch (_that) {
case _TailscalePeer():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TailscalePeer value)?  $default,){
final _that = this;
switch (_that) {
case _TailscalePeer() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'host-name')  String hostName, @JsonKey(name: 'dns-name')  String dnsName,  String os, @JsonKey(name: 'tailscale-ips')  List<String> tailscaleIps,  bool online,  bool active, @JsonKey(name: 'cur-addr')  String curAddr,  String relay, @JsonKey(name: 'peer-relay')  String peerRelay, @JsonKey(name: 'rx-bytes')  int rxBytes, @JsonKey(name: 'tx-bytes')  int txBytes, @JsonKey(name: 'last-seen')  DateTime? lastSeen, @JsonKey(name: 'last-handshake')  DateTime? lastHandshake, @JsonKey(name: 'exit-node')  bool exitNode, @JsonKey(name: 'exit-node-option')  bool exitNodeOption, @JsonKey(name: 'primary-routes')  List<String> primaryRoutes,  List<String> tags, @JsonKey(name: 'can-receive-files')  bool canReceiveFiles, @JsonKey(name: 'no-file-sharing-reason')  String noFileSharingReason,  bool expired, @JsonKey(name: 'key-expiry')  DateTime? keyExpiry)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TailscalePeer() when $default != null:
return $default(_that.id,_that.hostName,_that.dnsName,_that.os,_that.tailscaleIps,_that.online,_that.active,_that.curAddr,_that.relay,_that.peerRelay,_that.rxBytes,_that.txBytes,_that.lastSeen,_that.lastHandshake,_that.exitNode,_that.exitNodeOption,_that.primaryRoutes,_that.tags,_that.canReceiveFiles,_that.noFileSharingReason,_that.expired,_that.keyExpiry);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'host-name')  String hostName, @JsonKey(name: 'dns-name')  String dnsName,  String os, @JsonKey(name: 'tailscale-ips')  List<String> tailscaleIps,  bool online,  bool active, @JsonKey(name: 'cur-addr')  String curAddr,  String relay, @JsonKey(name: 'peer-relay')  String peerRelay, @JsonKey(name: 'rx-bytes')  int rxBytes, @JsonKey(name: 'tx-bytes')  int txBytes, @JsonKey(name: 'last-seen')  DateTime? lastSeen, @JsonKey(name: 'last-handshake')  DateTime? lastHandshake, @JsonKey(name: 'exit-node')  bool exitNode, @JsonKey(name: 'exit-node-option')  bool exitNodeOption, @JsonKey(name: 'primary-routes')  List<String> primaryRoutes,  List<String> tags, @JsonKey(name: 'can-receive-files')  bool canReceiveFiles, @JsonKey(name: 'no-file-sharing-reason')  String noFileSharingReason,  bool expired, @JsonKey(name: 'key-expiry')  DateTime? keyExpiry)  $default,) {final _that = this;
switch (_that) {
case _TailscalePeer():
return $default(_that.id,_that.hostName,_that.dnsName,_that.os,_that.tailscaleIps,_that.online,_that.active,_that.curAddr,_that.relay,_that.peerRelay,_that.rxBytes,_that.txBytes,_that.lastSeen,_that.lastHandshake,_that.exitNode,_that.exitNodeOption,_that.primaryRoutes,_that.tags,_that.canReceiveFiles,_that.noFileSharingReason,_that.expired,_that.keyExpiry);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'host-name')  String hostName, @JsonKey(name: 'dns-name')  String dnsName,  String os, @JsonKey(name: 'tailscale-ips')  List<String> tailscaleIps,  bool online,  bool active, @JsonKey(name: 'cur-addr')  String curAddr,  String relay, @JsonKey(name: 'peer-relay')  String peerRelay, @JsonKey(name: 'rx-bytes')  int rxBytes, @JsonKey(name: 'tx-bytes')  int txBytes, @JsonKey(name: 'last-seen')  DateTime? lastSeen, @JsonKey(name: 'last-handshake')  DateTime? lastHandshake, @JsonKey(name: 'exit-node')  bool exitNode, @JsonKey(name: 'exit-node-option')  bool exitNodeOption, @JsonKey(name: 'primary-routes')  List<String> primaryRoutes,  List<String> tags, @JsonKey(name: 'can-receive-files')  bool canReceiveFiles, @JsonKey(name: 'no-file-sharing-reason')  String noFileSharingReason,  bool expired, @JsonKey(name: 'key-expiry')  DateTime? keyExpiry)?  $default,) {final _that = this;
switch (_that) {
case _TailscalePeer() when $default != null:
return $default(_that.id,_that.hostName,_that.dnsName,_that.os,_that.tailscaleIps,_that.online,_that.active,_that.curAddr,_that.relay,_that.peerRelay,_that.rxBytes,_that.txBytes,_that.lastSeen,_that.lastHandshake,_that.exitNode,_that.exitNodeOption,_that.primaryRoutes,_that.tags,_that.canReceiveFiles,_that.noFileSharingReason,_that.expired,_that.keyExpiry);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TailscalePeer implements TailscalePeer {
  const _TailscalePeer({this.id = '', @JsonKey(name: 'host-name') this.hostName = '', @JsonKey(name: 'dns-name') this.dnsName = '', this.os = '', @JsonKey(name: 'tailscale-ips')  List<String> tailscaleIps = const [], this.online = false, this.active = false, @JsonKey(name: 'cur-addr') this.curAddr = '', this.relay = '', @JsonKey(name: 'peer-relay') this.peerRelay = '', @JsonKey(name: 'rx-bytes') this.rxBytes = 0, @JsonKey(name: 'tx-bytes') this.txBytes = 0, @JsonKey(name: 'last-seen') this.lastSeen, @JsonKey(name: 'last-handshake') this.lastHandshake, @JsonKey(name: 'exit-node') this.exitNode = false, @JsonKey(name: 'exit-node-option') this.exitNodeOption = false, @JsonKey(name: 'primary-routes')  List<String> primaryRoutes = const [],  List<String> tags = const [], @JsonKey(name: 'can-receive-files') this.canReceiveFiles = false, @JsonKey(name: 'no-file-sharing-reason') this.noFileSharingReason = '', this.expired = false, @JsonKey(name: 'key-expiry') this.keyExpiry}): _tailscaleIps = tailscaleIps,_primaryRoutes = primaryRoutes,_tags = tags;
  factory _TailscalePeer.fromJson(Map<String, dynamic> json) => _$TailscalePeerFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey(name: 'host-name') final  String hostName;
@override@JsonKey(name: 'dns-name') final  String dnsName;
@override@JsonKey() final  String os;
 final  List<String> _tailscaleIps;
@override@JsonKey(name: 'tailscale-ips') List<String> get tailscaleIps {
  if (_tailscaleIps is EqualUnmodifiableListView) return _tailscaleIps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tailscaleIps);
}

@override@JsonKey() final  bool online;
@override@JsonKey() final  bool active;
@override@JsonKey(name: 'cur-addr') final  String curAddr;
@override@JsonKey() final  String relay;
@override@JsonKey(name: 'peer-relay') final  String peerRelay;
@override@JsonKey(name: 'rx-bytes') final  int rxBytes;
@override@JsonKey(name: 'tx-bytes') final  int txBytes;
@override@JsonKey(name: 'last-seen') final  DateTime? lastSeen;
@override@JsonKey(name: 'last-handshake') final  DateTime? lastHandshake;
@override@JsonKey(name: 'exit-node') final  bool exitNode;
@override@JsonKey(name: 'exit-node-option') final  bool exitNodeOption;
 final  List<String> _primaryRoutes;
@override@JsonKey(name: 'primary-routes') List<String> get primaryRoutes {
  if (_primaryRoutes is EqualUnmodifiableListView) return _primaryRoutes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_primaryRoutes);
}

 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(name: 'can-receive-files') final  bool canReceiveFiles;
@override@JsonKey(name: 'no-file-sharing-reason') final  String noFileSharingReason;
@override@JsonKey() final  bool expired;
@override@JsonKey(name: 'key-expiry') final  DateTime? keyExpiry;

/// Create a copy of TailscalePeer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TailscalePeerCopyWith<_TailscalePeer> get copyWith => __$TailscalePeerCopyWithImpl<_TailscalePeer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TailscalePeerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TailscalePeer&&(identical(other.id, id) || other.id == id)&&(identical(other.hostName, hostName) || other.hostName == hostName)&&(identical(other.dnsName, dnsName) || other.dnsName == dnsName)&&(identical(other.os, os) || other.os == os)&&const DeepCollectionEquality().equals(other.tailscaleIps, _tailscaleIps)&&(identical(other.online, online) || other.online == online)&&(identical(other.active, active) || other.active == active)&&(identical(other.curAddr, curAddr) || other.curAddr == curAddr)&&(identical(other.relay, relay) || other.relay == relay)&&(identical(other.peerRelay, peerRelay) || other.peerRelay == peerRelay)&&(identical(other.rxBytes, rxBytes) || other.rxBytes == rxBytes)&&(identical(other.txBytes, txBytes) || other.txBytes == txBytes)&&(identical(other.lastSeen, lastSeen) || other.lastSeen == lastSeen)&&(identical(other.lastHandshake, lastHandshake) || other.lastHandshake == lastHandshake)&&(identical(other.exitNode, exitNode) || other.exitNode == exitNode)&&(identical(other.exitNodeOption, exitNodeOption) || other.exitNodeOption == exitNodeOption)&&const DeepCollectionEquality().equals(other.primaryRoutes, _primaryRoutes)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.canReceiveFiles, canReceiveFiles) || other.canReceiveFiles == canReceiveFiles)&&(identical(other.noFileSharingReason, noFileSharingReason) || other.noFileSharingReason == noFileSharingReason)&&(identical(other.expired, expired) || other.expired == expired)&&(identical(other.keyExpiry, keyExpiry) || other.keyExpiry == keyExpiry));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,hostName,dnsName,os,const DeepCollectionEquality().hash(_tailscaleIps),online,active,curAddr,relay,peerRelay,rxBytes,txBytes,lastSeen,lastHandshake,exitNode,exitNodeOption,const DeepCollectionEquality().hash(_primaryRoutes),const DeepCollectionEquality().hash(_tags),canReceiveFiles,noFileSharingReason,expired,keyExpiry]);
}

@override
String toString() {
    return 'TailscalePeer(id: $id, hostName: $hostName, dnsName: $dnsName, os: $os, tailscaleIps: $tailscaleIps, online: $online, active: $active, curAddr: $curAddr, relay: $relay, peerRelay: $peerRelay, rxBytes: $rxBytes, txBytes: $txBytes, lastSeen: $lastSeen, lastHandshake: $lastHandshake, exitNode: $exitNode, exitNodeOption: $exitNodeOption, primaryRoutes: $primaryRoutes, tags: $tags, canReceiveFiles: $canReceiveFiles, noFileSharingReason: $noFileSharingReason, expired: $expired, keyExpiry: $keyExpiry)';
}


}

/// @nodoc
abstract mixin class _$TailscalePeerCopyWith<$Res> implements $TailscalePeerCopyWith<$Res> {
  factory _$TailscalePeerCopyWith(_TailscalePeer value, $Res Function(_TailscalePeer) _then) = __$TailscalePeerCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'host-name') String hostName,@JsonKey(name: 'dns-name') String dnsName, String os,@JsonKey(name: 'tailscale-ips') List<String> tailscaleIps, bool online, bool active,@JsonKey(name: 'cur-addr') String curAddr, String relay,@JsonKey(name: 'peer-relay') String peerRelay,@JsonKey(name: 'rx-bytes') int rxBytes,@JsonKey(name: 'tx-bytes') int txBytes,@JsonKey(name: 'last-seen') DateTime? lastSeen,@JsonKey(name: 'last-handshake') DateTime? lastHandshake,@JsonKey(name: 'exit-node') bool exitNode,@JsonKey(name: 'exit-node-option') bool exitNodeOption,@JsonKey(name: 'primary-routes') List<String> primaryRoutes, List<String> tags,@JsonKey(name: 'can-receive-files') bool canReceiveFiles,@JsonKey(name: 'no-file-sharing-reason') String noFileSharingReason, bool expired,@JsonKey(name: 'key-expiry') DateTime? keyExpiry
});




}
/// @nodoc
class __$TailscalePeerCopyWithImpl<$Res>
    implements _$TailscalePeerCopyWith<$Res> {
  __$TailscalePeerCopyWithImpl(this._self, this._then);

  final _TailscalePeer _self;
  final $Res Function(_TailscalePeer) _then;

/// Create a copy of TailscalePeer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? hostName = null,Object? dnsName = null,Object? os = null,Object? tailscaleIps = null,Object? online = null,Object? active = null,Object? curAddr = null,Object? relay = null,Object? peerRelay = null,Object? rxBytes = null,Object? txBytes = null,Object? lastSeen = freezed,Object? lastHandshake = freezed,Object? exitNode = null,Object? exitNodeOption = null,Object? primaryRoutes = null,Object? tags = null,Object? canReceiveFiles = null,Object? noFileSharingReason = null,Object? expired = null,Object? keyExpiry = freezed,}) {
  return _then(_TailscalePeer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hostName: null == hostName ? _self.hostName : hostName // ignore: cast_nullable_to_non_nullable
as String,dnsName: null == dnsName ? _self.dnsName : dnsName // ignore: cast_nullable_to_non_nullable
as String,os: null == os ? _self.os : os // ignore: cast_nullable_to_non_nullable
as String,tailscaleIps: null == tailscaleIps ? _self._tailscaleIps : tailscaleIps // ignore: cast_nullable_to_non_nullable
as List<String>,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,curAddr: null == curAddr ? _self.curAddr : curAddr // ignore: cast_nullable_to_non_nullable
as String,relay: null == relay ? _self.relay : relay // ignore: cast_nullable_to_non_nullable
as String,peerRelay: null == peerRelay ? _self.peerRelay : peerRelay // ignore: cast_nullable_to_non_nullable
as String,rxBytes: null == rxBytes ? _self.rxBytes : rxBytes // ignore: cast_nullable_to_non_nullable
as int,txBytes: null == txBytes ? _self.txBytes : txBytes // ignore: cast_nullable_to_non_nullable
as int,lastSeen: freezed == lastSeen ? _self.lastSeen : lastSeen // ignore: cast_nullable_to_non_nullable
as DateTime?,lastHandshake: freezed == lastHandshake ? _self.lastHandshake : lastHandshake // ignore: cast_nullable_to_non_nullable
as DateTime?,exitNode: null == exitNode ? _self.exitNode : exitNode // ignore: cast_nullable_to_non_nullable
as bool,exitNodeOption: null == exitNodeOption ? _self.exitNodeOption : exitNodeOption // ignore: cast_nullable_to_non_nullable
as bool,primaryRoutes: null == primaryRoutes ? _self._primaryRoutes : primaryRoutes // ignore: cast_nullable_to_non_nullable
as List<String>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,canReceiveFiles: null == canReceiveFiles ? _self.canReceiveFiles : canReceiveFiles // ignore: cast_nullable_to_non_nullable
as bool,noFileSharingReason: null == noFileSharingReason ? _self.noFileSharingReason : noFileSharingReason // ignore: cast_nullable_to_non_nullable
as String,expired: null == expired ? _self.expired : expired // ignore: cast_nullable_to_non_nullable
as bool,keyExpiry: freezed == keyExpiry ? _self.keyExpiry : keyExpiry // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$TaildropTransfer {

@JsonKey(name: 'transfer-id') String get transferId; TaildropTransferDirection get direction; TaildropTransferStatus get status;@JsonKey(name: 'file-name') String get fileName; String get path;@JsonKey(name: 'peer-id') String get peerId;@JsonKey(name: 'peer-name') String get peerName;@JsonKey(name: 'sent-bytes') int get sentBytes;@JsonKey(name: 'total-bytes') int get totalBytes; DateTime get time; String get error;
/// Create a copy of TaildropTransfer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaildropTransferCopyWith<TaildropTransfer> get copyWith => _$TaildropTransferCopyWithImpl<TaildropTransfer>(this as TaildropTransfer, _$identity);

  /// Serializes this TaildropTransfer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaildropTransfer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaildropTransfer&&(identical(other.transferId, _this.transferId) || other.transferId == _this.transferId)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.peerId, _this.peerId) || other.peerId == _this.peerId)&&(identical(other.peerName, _this.peerName) || other.peerName == _this.peerName)&&(identical(other.sentBytes, _this.sentBytes) || other.sentBytes == _this.sentBytes)&&(identical(other.totalBytes, _this.totalBytes) || other.totalBytes == _this.totalBytes)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaildropTransfer;
  return Object.hash(runtimeType,_this.transferId,_this.direction,_this.status,_this.fileName,_this.path,_this.peerId,_this.peerName,_this.sentBytes,_this.totalBytes,_this.time,_this.error);
}

@override
String toString() {
  final _this = this as TaildropTransfer;
  return 'TaildropTransfer(transferId: ${_this.transferId}, direction: ${_this.direction}, status: ${_this.status}, fileName: ${_this.fileName}, path: ${_this.path}, peerId: ${_this.peerId}, peerName: ${_this.peerName}, sentBytes: ${_this.sentBytes}, totalBytes: ${_this.totalBytes}, time: ${_this.time}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $TaildropTransferCopyWith<$Res>  {
  factory $TaildropTransferCopyWith(TaildropTransfer value, $Res Function(TaildropTransfer) _then) = _$TaildropTransferCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'transfer-id') String transferId, TaildropTransferDirection direction, TaildropTransferStatus status,@JsonKey(name: 'file-name') String fileName, String path,@JsonKey(name: 'peer-id') String peerId,@JsonKey(name: 'peer-name') String peerName,@JsonKey(name: 'sent-bytes') int sentBytes,@JsonKey(name: 'total-bytes') int totalBytes, DateTime time, String error
});




}
/// @nodoc
class _$TaildropTransferCopyWithImpl<$Res>
    implements $TaildropTransferCopyWith<$Res> {
  _$TaildropTransferCopyWithImpl(this._self, this._then);

  final TaildropTransfer _self;
  final $Res Function(TaildropTransfer) _then;

/// Create a copy of TaildropTransfer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? transferId = null,Object? direction = null,Object? status = null,Object? fileName = null,Object? path = null,Object? peerId = null,Object? peerName = null,Object? sentBytes = null,Object? totalBytes = null,Object? time = null,Object? error = null,}) {
  return _then(TaildropTransfer(
transferId: null == transferId ? _self.transferId : transferId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as TaildropTransferDirection,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaildropTransferStatus,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,peerId: null == peerId ? _self.peerId : peerId // ignore: cast_nullable_to_non_nullable
as String,peerName: null == peerName ? _self.peerName : peerName // ignore: cast_nullable_to_non_nullable
as String,sentBytes: null == sentBytes ? _self.sentBytes : sentBytes // ignore: cast_nullable_to_non_nullable
as int,totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TaildropTransfer].
extension TaildropTransferPatterns on TaildropTransfer {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaildropTransfer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaildropTransfer() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaildropTransfer value)  $default,){
final _that = this;
switch (_that) {
case _TaildropTransfer():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaildropTransfer value)?  $default,){
final _that = this;
switch (_that) {
case _TaildropTransfer() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'transfer-id')  String transferId,  TaildropTransferDirection direction,  TaildropTransferStatus status, @JsonKey(name: 'file-name')  String fileName,  String path, @JsonKey(name: 'peer-id')  String peerId, @JsonKey(name: 'peer-name')  String peerName, @JsonKey(name: 'sent-bytes')  int sentBytes, @JsonKey(name: 'total-bytes')  int totalBytes,  DateTime time,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaildropTransfer() when $default != null:
return $default(_that.transferId,_that.direction,_that.status,_that.fileName,_that.path,_that.peerId,_that.peerName,_that.sentBytes,_that.totalBytes,_that.time,_that.error);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'transfer-id')  String transferId,  TaildropTransferDirection direction,  TaildropTransferStatus status, @JsonKey(name: 'file-name')  String fileName,  String path, @JsonKey(name: 'peer-id')  String peerId, @JsonKey(name: 'peer-name')  String peerName, @JsonKey(name: 'sent-bytes')  int sentBytes, @JsonKey(name: 'total-bytes')  int totalBytes,  DateTime time,  String error)  $default,) {final _that = this;
switch (_that) {
case _TaildropTransfer():
return $default(_that.transferId,_that.direction,_that.status,_that.fileName,_that.path,_that.peerId,_that.peerName,_that.sentBytes,_that.totalBytes,_that.time,_that.error);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'transfer-id')  String transferId,  TaildropTransferDirection direction,  TaildropTransferStatus status, @JsonKey(name: 'file-name')  String fileName,  String path, @JsonKey(name: 'peer-id')  String peerId, @JsonKey(name: 'peer-name')  String peerName, @JsonKey(name: 'sent-bytes')  int sentBytes, @JsonKey(name: 'total-bytes')  int totalBytes,  DateTime time,  String error)?  $default,) {final _that = this;
switch (_that) {
case _TaildropTransfer() when $default != null:
return $default(_that.transferId,_that.direction,_that.status,_that.fileName,_that.path,_that.peerId,_that.peerName,_that.sentBytes,_that.totalBytes,_that.time,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaildropTransfer implements TaildropTransfer {
  const _TaildropTransfer({@JsonKey(name: 'transfer-id') this.transferId = '', this.direction = TaildropTransferDirection.receive, this.status = TaildropTransferStatus.done, @JsonKey(name: 'file-name') this.fileName = '', this.path = '', @JsonKey(name: 'peer-id') this.peerId = '', @JsonKey(name: 'peer-name') this.peerName = '', @JsonKey(name: 'sent-bytes') this.sentBytes = 0, @JsonKey(name: 'total-bytes') this.totalBytes = 0, required this.time, this.error = ''});
  factory _TaildropTransfer.fromJson(Map<String, dynamic> json) => _$TaildropTransferFromJson(json);

@override@JsonKey(name: 'transfer-id') final  String transferId;
@override@JsonKey() final  TaildropTransferDirection direction;
@override@JsonKey() final  TaildropTransferStatus status;
@override@JsonKey(name: 'file-name') final  String fileName;
@override@JsonKey() final  String path;
@override@JsonKey(name: 'peer-id') final  String peerId;
@override@JsonKey(name: 'peer-name') final  String peerName;
@override@JsonKey(name: 'sent-bytes') final  int sentBytes;
@override@JsonKey(name: 'total-bytes') final  int totalBytes;
@override final  DateTime time;
@override@JsonKey() final  String error;

/// Create a copy of TaildropTransfer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaildropTransferCopyWith<_TaildropTransfer> get copyWith => __$TaildropTransferCopyWithImpl<_TaildropTransfer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaildropTransferToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaildropTransfer&&(identical(other.transferId, transferId) || other.transferId == transferId)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.status, status) || other.status == status)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.path, path) || other.path == path)&&(identical(other.peerId, peerId) || other.peerId == peerId)&&(identical(other.peerName, peerName) || other.peerName == peerName)&&(identical(other.sentBytes, sentBytes) || other.sentBytes == sentBytes)&&(identical(other.totalBytes, totalBytes) || other.totalBytes == totalBytes)&&(identical(other.time, time) || other.time == time)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,transferId,direction,status,fileName,path,peerId,peerName,sentBytes,totalBytes,time,error);
}

@override
String toString() {
    return 'TaildropTransfer(transferId: $transferId, direction: $direction, status: $status, fileName: $fileName, path: $path, peerId: $peerId, peerName: $peerName, sentBytes: $sentBytes, totalBytes: $totalBytes, time: $time, error: $error)';
}


}

/// @nodoc
abstract mixin class _$TaildropTransferCopyWith<$Res> implements $TaildropTransferCopyWith<$Res> {
  factory _$TaildropTransferCopyWith(_TaildropTransfer value, $Res Function(_TaildropTransfer) _then) = __$TaildropTransferCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'transfer-id') String transferId, TaildropTransferDirection direction, TaildropTransferStatus status,@JsonKey(name: 'file-name') String fileName, String path,@JsonKey(name: 'peer-id') String peerId,@JsonKey(name: 'peer-name') String peerName,@JsonKey(name: 'sent-bytes') int sentBytes,@JsonKey(name: 'total-bytes') int totalBytes, DateTime time, String error
});




}
/// @nodoc
class __$TaildropTransferCopyWithImpl<$Res>
    implements _$TaildropTransferCopyWith<$Res> {
  __$TaildropTransferCopyWithImpl(this._self, this._then);

  final _TaildropTransfer _self;
  final $Res Function(_TaildropTransfer) _then;

/// Create a copy of TaildropTransfer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? transferId = null,Object? direction = null,Object? status = null,Object? fileName = null,Object? path = null,Object? peerId = null,Object? peerName = null,Object? sentBytes = null,Object? totalBytes = null,Object? time = null,Object? error = null,}) {
  return _then(_TaildropTransfer(
transferId: null == transferId ? _self.transferId : transferId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as TaildropTransferDirection,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaildropTransferStatus,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,peerId: null == peerId ? _self.peerId : peerId // ignore: cast_nullable_to_non_nullable
as String,peerName: null == peerName ? _self.peerName : peerName // ignore: cast_nullable_to_non_nullable
as String,sentBytes: null == sentBytes ? _self.sentBytes : sentBytes // ignore: cast_nullable_to_non_nullable
as int,totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TailscaleStatus {

 bool get configured;@JsonKey(name: 'proxy-name') String get proxyName;@JsonKey(name: 'backend-state') String get backendState;@JsonKey(name: 'auth-url') String get authUrl;@JsonKey(name: 'tailnet-name') String get tailnetName;@JsonKey(name: 'magic-dns-suffix') String get magicDnsSuffix;@JsonKey(name: 'magic-dns-enabled') bool get magicDnsEnabled; List<String> get health; TailscalePeer? get self; List<TailscalePeer> get peers;@JsonKey(name: 'exit-node-id') String get exitNodeId;@JsonKey(name: 'drop-dir') String get dropDir;@JsonKey(name: 'taildrop-enabled') bool get taildropEnabled;@JsonKey(name: 'recent-transfers') List<TaildropTransfer> get recentTransfers;
/// Create a copy of TailscaleStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TailscaleStatusCopyWith<TailscaleStatus> get copyWith => _$TailscaleStatusCopyWithImpl<TailscaleStatus>(this as TailscaleStatus, _$identity);

  /// Serializes this TailscaleStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TailscaleStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TailscaleStatus&&(identical(other.configured, _this.configured) || other.configured == _this.configured)&&(identical(other.proxyName, _this.proxyName) || other.proxyName == _this.proxyName)&&(identical(other.backendState, _this.backendState) || other.backendState == _this.backendState)&&(identical(other.authUrl, _this.authUrl) || other.authUrl == _this.authUrl)&&(identical(other.tailnetName, _this.tailnetName) || other.tailnetName == _this.tailnetName)&&(identical(other.magicDnsSuffix, _this.magicDnsSuffix) || other.magicDnsSuffix == _this.magicDnsSuffix)&&(identical(other.magicDnsEnabled, _this.magicDnsEnabled) || other.magicDnsEnabled == _this.magicDnsEnabled)&&const DeepCollectionEquality().equals(other.health, _this.health)&&(identical(other.self, _this.self) || other.self == _this.self)&&const DeepCollectionEquality().equals(other.peers, _this.peers)&&(identical(other.exitNodeId, _this.exitNodeId) || other.exitNodeId == _this.exitNodeId)&&(identical(other.dropDir, _this.dropDir) || other.dropDir == _this.dropDir)&&(identical(other.taildropEnabled, _this.taildropEnabled) || other.taildropEnabled == _this.taildropEnabled)&&const DeepCollectionEquality().equals(other.recentTransfers, _this.recentTransfers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TailscaleStatus;
  return Object.hash(runtimeType,_this.configured,_this.proxyName,_this.backendState,_this.authUrl,_this.tailnetName,_this.magicDnsSuffix,_this.magicDnsEnabled,const DeepCollectionEquality().hash(_this.health),_this.self,const DeepCollectionEquality().hash(_this.peers),_this.exitNodeId,_this.dropDir,_this.taildropEnabled,const DeepCollectionEquality().hash(_this.recentTransfers));
}

@override
String toString() {
  final _this = this as TailscaleStatus;
  return 'TailscaleStatus(configured: ${_this.configured}, proxyName: ${_this.proxyName}, backendState: ${_this.backendState}, authUrl: ${_this.authUrl}, tailnetName: ${_this.tailnetName}, magicDnsSuffix: ${_this.magicDnsSuffix}, magicDnsEnabled: ${_this.magicDnsEnabled}, health: ${_this.health}, self: ${_this.self}, peers: ${_this.peers}, exitNodeId: ${_this.exitNodeId}, dropDir: ${_this.dropDir}, taildropEnabled: ${_this.taildropEnabled}, recentTransfers: ${_this.recentTransfers})';
}


}

/// @nodoc
abstract mixin class $TailscaleStatusCopyWith<$Res>  {
  factory $TailscaleStatusCopyWith(TailscaleStatus value, $Res Function(TailscaleStatus) _then) = _$TailscaleStatusCopyWithImpl;
@useResult
$Res call({
 bool configured,@JsonKey(name: 'proxy-name') String proxyName,@JsonKey(name: 'backend-state') String backendState,@JsonKey(name: 'auth-url') String authUrl,@JsonKey(name: 'tailnet-name') String tailnetName,@JsonKey(name: 'magic-dns-suffix') String magicDnsSuffix,@JsonKey(name: 'magic-dns-enabled') bool magicDnsEnabled, List<String> health, TailscalePeer? self, List<TailscalePeer> peers,@JsonKey(name: 'exit-node-id') String exitNodeId,@JsonKey(name: 'drop-dir') String dropDir,@JsonKey(name: 'taildrop-enabled') bool taildropEnabled,@JsonKey(name: 'recent-transfers') List<TaildropTransfer> recentTransfers
});


$TailscalePeerCopyWith<$Res>? get self;

}
/// @nodoc
class _$TailscaleStatusCopyWithImpl<$Res>
    implements $TailscaleStatusCopyWith<$Res> {
  _$TailscaleStatusCopyWithImpl(this._self, this._then);

  final TailscaleStatus _self;
  final $Res Function(TailscaleStatus) _then;

/// Create a copy of TailscaleStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? configured = null,Object? proxyName = null,Object? backendState = null,Object? authUrl = null,Object? tailnetName = null,Object? magicDnsSuffix = null,Object? magicDnsEnabled = null,Object? health = null,Object? self = freezed,Object? peers = null,Object? exitNodeId = null,Object? dropDir = null,Object? taildropEnabled = null,Object? recentTransfers = null,}) {
  return _then(TailscaleStatus(
configured: null == configured ? _self.configured : configured // ignore: cast_nullable_to_non_nullable
as bool,proxyName: null == proxyName ? _self.proxyName : proxyName // ignore: cast_nullable_to_non_nullable
as String,backendState: null == backendState ? _self.backendState : backendState // ignore: cast_nullable_to_non_nullable
as String,authUrl: null == authUrl ? _self.authUrl : authUrl // ignore: cast_nullable_to_non_nullable
as String,tailnetName: null == tailnetName ? _self.tailnetName : tailnetName // ignore: cast_nullable_to_non_nullable
as String,magicDnsSuffix: null == magicDnsSuffix ? _self.magicDnsSuffix : magicDnsSuffix // ignore: cast_nullable_to_non_nullable
as String,magicDnsEnabled: null == magicDnsEnabled ? _self.magicDnsEnabled : magicDnsEnabled // ignore: cast_nullable_to_non_nullable
as bool,health: null == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as List<String>,self: freezed == self ? _self.self : self // ignore: cast_nullable_to_non_nullable
as TailscalePeer?,peers: null == peers ? _self.peers : peers // ignore: cast_nullable_to_non_nullable
as List<TailscalePeer>,exitNodeId: null == exitNodeId ? _self.exitNodeId : exitNodeId // ignore: cast_nullable_to_non_nullable
as String,dropDir: null == dropDir ? _self.dropDir : dropDir // ignore: cast_nullable_to_non_nullable
as String,taildropEnabled: null == taildropEnabled ? _self.taildropEnabled : taildropEnabled // ignore: cast_nullable_to_non_nullable
as bool,recentTransfers: null == recentTransfers ? _self.recentTransfers : recentTransfers // ignore: cast_nullable_to_non_nullable
as List<TaildropTransfer>,
  ));
}
/// Create a copy of TailscaleStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TailscalePeerCopyWith<$Res>? get self {
    if (_self.self == null) {
    return null;
  }

  return $TailscalePeerCopyWith<$Res>(_self.self!, (value) {
    return _then(_self.copyWith(self: value));
  });
}
}


/// Adds pattern-matching-related methods to [TailscaleStatus].
extension TailscaleStatusPatterns on TailscaleStatus {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TailscaleStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TailscaleStatus() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TailscaleStatus value)  $default,){
final _that = this;
switch (_that) {
case _TailscaleStatus():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TailscaleStatus value)?  $default,){
final _that = this;
switch (_that) {
case _TailscaleStatus() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool configured, @JsonKey(name: 'proxy-name')  String proxyName, @JsonKey(name: 'backend-state')  String backendState, @JsonKey(name: 'auth-url')  String authUrl, @JsonKey(name: 'tailnet-name')  String tailnetName, @JsonKey(name: 'magic-dns-suffix')  String magicDnsSuffix, @JsonKey(name: 'magic-dns-enabled')  bool magicDnsEnabled,  List<String> health,  TailscalePeer? self,  List<TailscalePeer> peers, @JsonKey(name: 'exit-node-id')  String exitNodeId, @JsonKey(name: 'drop-dir')  String dropDir, @JsonKey(name: 'taildrop-enabled')  bool taildropEnabled, @JsonKey(name: 'recent-transfers')  List<TaildropTransfer> recentTransfers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TailscaleStatus() when $default != null:
return $default(_that.configured,_that.proxyName,_that.backendState,_that.authUrl,_that.tailnetName,_that.magicDnsSuffix,_that.magicDnsEnabled,_that.health,_that.self,_that.peers,_that.exitNodeId,_that.dropDir,_that.taildropEnabled,_that.recentTransfers);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool configured, @JsonKey(name: 'proxy-name')  String proxyName, @JsonKey(name: 'backend-state')  String backendState, @JsonKey(name: 'auth-url')  String authUrl, @JsonKey(name: 'tailnet-name')  String tailnetName, @JsonKey(name: 'magic-dns-suffix')  String magicDnsSuffix, @JsonKey(name: 'magic-dns-enabled')  bool magicDnsEnabled,  List<String> health,  TailscalePeer? self,  List<TailscalePeer> peers, @JsonKey(name: 'exit-node-id')  String exitNodeId, @JsonKey(name: 'drop-dir')  String dropDir, @JsonKey(name: 'taildrop-enabled')  bool taildropEnabled, @JsonKey(name: 'recent-transfers')  List<TaildropTransfer> recentTransfers)  $default,) {final _that = this;
switch (_that) {
case _TailscaleStatus():
return $default(_that.configured,_that.proxyName,_that.backendState,_that.authUrl,_that.tailnetName,_that.magicDnsSuffix,_that.magicDnsEnabled,_that.health,_that.self,_that.peers,_that.exitNodeId,_that.dropDir,_that.taildropEnabled,_that.recentTransfers);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool configured, @JsonKey(name: 'proxy-name')  String proxyName, @JsonKey(name: 'backend-state')  String backendState, @JsonKey(name: 'auth-url')  String authUrl, @JsonKey(name: 'tailnet-name')  String tailnetName, @JsonKey(name: 'magic-dns-suffix')  String magicDnsSuffix, @JsonKey(name: 'magic-dns-enabled')  bool magicDnsEnabled,  List<String> health,  TailscalePeer? self,  List<TailscalePeer> peers, @JsonKey(name: 'exit-node-id')  String exitNodeId, @JsonKey(name: 'drop-dir')  String dropDir, @JsonKey(name: 'taildrop-enabled')  bool taildropEnabled, @JsonKey(name: 'recent-transfers')  List<TaildropTransfer> recentTransfers)?  $default,) {final _that = this;
switch (_that) {
case _TailscaleStatus() when $default != null:
return $default(_that.configured,_that.proxyName,_that.backendState,_that.authUrl,_that.tailnetName,_that.magicDnsSuffix,_that.magicDnsEnabled,_that.health,_that.self,_that.peers,_that.exitNodeId,_that.dropDir,_that.taildropEnabled,_that.recentTransfers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TailscaleStatus implements TailscaleStatus {
  const _TailscaleStatus({this.configured = false, @JsonKey(name: 'proxy-name') this.proxyName = '', @JsonKey(name: 'backend-state') this.backendState = 'NotConfigured', @JsonKey(name: 'auth-url') this.authUrl = '', @JsonKey(name: 'tailnet-name') this.tailnetName = '', @JsonKey(name: 'magic-dns-suffix') this.magicDnsSuffix = '', @JsonKey(name: 'magic-dns-enabled') this.magicDnsEnabled = false,  List<String> health = const [], this.self,  List<TailscalePeer> peers = const [], @JsonKey(name: 'exit-node-id') this.exitNodeId = '', @JsonKey(name: 'drop-dir') this.dropDir = '', @JsonKey(name: 'taildrop-enabled') this.taildropEnabled = false, @JsonKey(name: 'recent-transfers')  List<TaildropTransfer> recentTransfers = const []}): _health = health,_peers = peers,_recentTransfers = recentTransfers;
  factory _TailscaleStatus.fromJson(Map<String, dynamic> json) => _$TailscaleStatusFromJson(json);

@override@JsonKey() final  bool configured;
@override@JsonKey(name: 'proxy-name') final  String proxyName;
@override@JsonKey(name: 'backend-state') final  String backendState;
@override@JsonKey(name: 'auth-url') final  String authUrl;
@override@JsonKey(name: 'tailnet-name') final  String tailnetName;
@override@JsonKey(name: 'magic-dns-suffix') final  String magicDnsSuffix;
@override@JsonKey(name: 'magic-dns-enabled') final  bool magicDnsEnabled;
 final  List<String> _health;
@override@JsonKey() List<String> get health {
  if (_health is EqualUnmodifiableListView) return _health;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_health);
}

@override final  TailscalePeer? self;
 final  List<TailscalePeer> _peers;
@override@JsonKey() List<TailscalePeer> get peers {
  if (_peers is EqualUnmodifiableListView) return _peers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_peers);
}

@override@JsonKey(name: 'exit-node-id') final  String exitNodeId;
@override@JsonKey(name: 'drop-dir') final  String dropDir;
@override@JsonKey(name: 'taildrop-enabled') final  bool taildropEnabled;
 final  List<TaildropTransfer> _recentTransfers;
@override@JsonKey(name: 'recent-transfers') List<TaildropTransfer> get recentTransfers {
  if (_recentTransfers is EqualUnmodifiableListView) return _recentTransfers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentTransfers);
}


/// Create a copy of TailscaleStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TailscaleStatusCopyWith<_TailscaleStatus> get copyWith => __$TailscaleStatusCopyWithImpl<_TailscaleStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TailscaleStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TailscaleStatus&&(identical(other.configured, configured) || other.configured == configured)&&(identical(other.proxyName, proxyName) || other.proxyName == proxyName)&&(identical(other.backendState, backendState) || other.backendState == backendState)&&(identical(other.authUrl, authUrl) || other.authUrl == authUrl)&&(identical(other.tailnetName, tailnetName) || other.tailnetName == tailnetName)&&(identical(other.magicDnsSuffix, magicDnsSuffix) || other.magicDnsSuffix == magicDnsSuffix)&&(identical(other.magicDnsEnabled, magicDnsEnabled) || other.magicDnsEnabled == magicDnsEnabled)&&const DeepCollectionEquality().equals(other.health, _health)&&(identical(other.self, self) || other.self == self)&&const DeepCollectionEquality().equals(other.peers, _peers)&&(identical(other.exitNodeId, exitNodeId) || other.exitNodeId == exitNodeId)&&(identical(other.dropDir, dropDir) || other.dropDir == dropDir)&&(identical(other.taildropEnabled, taildropEnabled) || other.taildropEnabled == taildropEnabled)&&const DeepCollectionEquality().equals(other.recentTransfers, _recentTransfers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,configured,proxyName,backendState,authUrl,tailnetName,magicDnsSuffix,magicDnsEnabled,const DeepCollectionEquality().hash(_health),self,const DeepCollectionEquality().hash(_peers),exitNodeId,dropDir,taildropEnabled,const DeepCollectionEquality().hash(_recentTransfers));
}

@override
String toString() {
    return 'TailscaleStatus(configured: $configured, proxyName: $proxyName, backendState: $backendState, authUrl: $authUrl, tailnetName: $tailnetName, magicDnsSuffix: $magicDnsSuffix, magicDnsEnabled: $magicDnsEnabled, health: $health, self: $self, peers: $peers, exitNodeId: $exitNodeId, dropDir: $dropDir, taildropEnabled: $taildropEnabled, recentTransfers: $recentTransfers)';
}


}

/// @nodoc
abstract mixin class _$TailscaleStatusCopyWith<$Res> implements $TailscaleStatusCopyWith<$Res> {
  factory _$TailscaleStatusCopyWith(_TailscaleStatus value, $Res Function(_TailscaleStatus) _then) = __$TailscaleStatusCopyWithImpl;
@override @useResult
$Res call({
 bool configured,@JsonKey(name: 'proxy-name') String proxyName,@JsonKey(name: 'backend-state') String backendState,@JsonKey(name: 'auth-url') String authUrl,@JsonKey(name: 'tailnet-name') String tailnetName,@JsonKey(name: 'magic-dns-suffix') String magicDnsSuffix,@JsonKey(name: 'magic-dns-enabled') bool magicDnsEnabled, List<String> health, TailscalePeer? self, List<TailscalePeer> peers,@JsonKey(name: 'exit-node-id') String exitNodeId,@JsonKey(name: 'drop-dir') String dropDir,@JsonKey(name: 'taildrop-enabled') bool taildropEnabled,@JsonKey(name: 'recent-transfers') List<TaildropTransfer> recentTransfers
});


@override $TailscalePeerCopyWith<$Res>? get self;

}
/// @nodoc
class __$TailscaleStatusCopyWithImpl<$Res>
    implements _$TailscaleStatusCopyWith<$Res> {
  __$TailscaleStatusCopyWithImpl(this._self, this._then);

  final _TailscaleStatus _self;
  final $Res Function(_TailscaleStatus) _then;

/// Create a copy of TailscaleStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? configured = null,Object? proxyName = null,Object? backendState = null,Object? authUrl = null,Object? tailnetName = null,Object? magicDnsSuffix = null,Object? magicDnsEnabled = null,Object? health = null,Object? self = freezed,Object? peers = null,Object? exitNodeId = null,Object? dropDir = null,Object? taildropEnabled = null,Object? recentTransfers = null,}) {
  return _then(_TailscaleStatus(
configured: null == configured ? _self.configured : configured // ignore: cast_nullable_to_non_nullable
as bool,proxyName: null == proxyName ? _self.proxyName : proxyName // ignore: cast_nullable_to_non_nullable
as String,backendState: null == backendState ? _self.backendState : backendState // ignore: cast_nullable_to_non_nullable
as String,authUrl: null == authUrl ? _self.authUrl : authUrl // ignore: cast_nullable_to_non_nullable
as String,tailnetName: null == tailnetName ? _self.tailnetName : tailnetName // ignore: cast_nullable_to_non_nullable
as String,magicDnsSuffix: null == magicDnsSuffix ? _self.magicDnsSuffix : magicDnsSuffix // ignore: cast_nullable_to_non_nullable
as String,magicDnsEnabled: null == magicDnsEnabled ? _self.magicDnsEnabled : magicDnsEnabled // ignore: cast_nullable_to_non_nullable
as bool,health: null == health ? _self._health : health // ignore: cast_nullable_to_non_nullable
as List<String>,self: freezed == self ? _self.self : self // ignore: cast_nullable_to_non_nullable
as TailscalePeer?,peers: null == peers ? _self._peers : peers // ignore: cast_nullable_to_non_nullable
as List<TailscalePeer>,exitNodeId: null == exitNodeId ? _self.exitNodeId : exitNodeId // ignore: cast_nullable_to_non_nullable
as String,dropDir: null == dropDir ? _self.dropDir : dropDir // ignore: cast_nullable_to_non_nullable
as String,taildropEnabled: null == taildropEnabled ? _self.taildropEnabled : taildropEnabled // ignore: cast_nullable_to_non_nullable
as bool,recentTransfers: null == recentTransfers ? _self._recentTransfers : recentTransfers // ignore: cast_nullable_to_non_nullable
as List<TaildropTransfer>,
  ));
}

/// Create a copy of TailscaleStatus
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TailscalePeerCopyWith<$Res>? get self {
    if (_self.self == null) {
    return null;
  }

  return $TailscalePeerCopyWith<$Res>(_self.self!, (value) {
    return _then(_self.copyWith(self: value));
  });
}
}


/// @nodoc
mixin _$TailscaleLoginResult {

@JsonKey(name: 'auth-url') String get authUrl;
/// Create a copy of TailscaleLoginResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TailscaleLoginResultCopyWith<TailscaleLoginResult> get copyWith => _$TailscaleLoginResultCopyWithImpl<TailscaleLoginResult>(this as TailscaleLoginResult, _$identity);

  /// Serializes this TailscaleLoginResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TailscaleLoginResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TailscaleLoginResult&&(identical(other.authUrl, _this.authUrl) || other.authUrl == _this.authUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TailscaleLoginResult;
  return Object.hash(runtimeType,_this.authUrl);
}

@override
String toString() {
  final _this = this as TailscaleLoginResult;
  return 'TailscaleLoginResult(authUrl: ${_this.authUrl})';
}


}

/// @nodoc
abstract mixin class $TailscaleLoginResultCopyWith<$Res>  {
  factory $TailscaleLoginResultCopyWith(TailscaleLoginResult value, $Res Function(TailscaleLoginResult) _then) = _$TailscaleLoginResultCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'auth-url') String authUrl
});




}
/// @nodoc
class _$TailscaleLoginResultCopyWithImpl<$Res>
    implements $TailscaleLoginResultCopyWith<$Res> {
  _$TailscaleLoginResultCopyWithImpl(this._self, this._then);

  final TailscaleLoginResult _self;
  final $Res Function(TailscaleLoginResult) _then;

/// Create a copy of TailscaleLoginResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? authUrl = null,}) {
  return _then(TailscaleLoginResult(
authUrl: null == authUrl ? _self.authUrl : authUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TailscaleLoginResult].
extension TailscaleLoginResultPatterns on TailscaleLoginResult {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TailscaleLoginResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TailscaleLoginResult() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TailscaleLoginResult value)  $default,){
final _that = this;
switch (_that) {
case _TailscaleLoginResult():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TailscaleLoginResult value)?  $default,){
final _that = this;
switch (_that) {
case _TailscaleLoginResult() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'auth-url')  String authUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TailscaleLoginResult() when $default != null:
return $default(_that.authUrl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'auth-url')  String authUrl)  $default,) {final _that = this;
switch (_that) {
case _TailscaleLoginResult():
return $default(_that.authUrl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'auth-url')  String authUrl)?  $default,) {final _that = this;
switch (_that) {
case _TailscaleLoginResult() when $default != null:
return $default(_that.authUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TailscaleLoginResult implements TailscaleLoginResult {
  const _TailscaleLoginResult({@JsonKey(name: 'auth-url') this.authUrl = ''});
  factory _TailscaleLoginResult.fromJson(Map<String, dynamic> json) => _$TailscaleLoginResultFromJson(json);

@override@JsonKey(name: 'auth-url') final  String authUrl;

/// Create a copy of TailscaleLoginResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TailscaleLoginResultCopyWith<_TailscaleLoginResult> get copyWith => __$TailscaleLoginResultCopyWithImpl<_TailscaleLoginResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TailscaleLoginResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TailscaleLoginResult&&(identical(other.authUrl, authUrl) || other.authUrl == authUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,authUrl);
}

@override
String toString() {
    return 'TailscaleLoginResult(authUrl: $authUrl)';
}


}

/// @nodoc
abstract mixin class _$TailscaleLoginResultCopyWith<$Res> implements $TailscaleLoginResultCopyWith<$Res> {
  factory _$TailscaleLoginResultCopyWith(_TailscaleLoginResult value, $Res Function(_TailscaleLoginResult) _then) = __$TailscaleLoginResultCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'auth-url') String authUrl
});




}
/// @nodoc
class __$TailscaleLoginResultCopyWithImpl<$Res>
    implements _$TailscaleLoginResultCopyWith<$Res> {
  __$TailscaleLoginResultCopyWithImpl(this._self, this._then);

  final _TailscaleLoginResult _self;
  final $Res Function(_TailscaleLoginResult) _then;

/// Create a copy of TailscaleLoginResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? authUrl = null,}) {
  return _then(_TailscaleLoginResult(
authUrl: null == authUrl ? _self.authUrl : authUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TailscalePingResult {

 String get ip;@JsonKey(name: 'node-ip') String get nodeIp;@JsonKey(name: 'node-name') String get nodeName;@JsonKey(name: 'latency-ms') double get latencyMs; bool get direct; String get endpoint;@JsonKey(name: 'derp-region-id') int get derpRegionId;@JsonKey(name: 'derp-region-code') String get derpRegionCode;@JsonKey(name: 'peer-relay') String get peerRelay;@JsonKey(name: 'peer-api-port') int get peerApiPort; String get err;
/// Create a copy of TailscalePingResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TailscalePingResultCopyWith<TailscalePingResult> get copyWith => _$TailscalePingResultCopyWithImpl<TailscalePingResult>(this as TailscalePingResult, _$identity);

  /// Serializes this TailscalePingResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TailscalePingResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TailscalePingResult&&(identical(other.ip, _this.ip) || other.ip == _this.ip)&&(identical(other.nodeIp, _this.nodeIp) || other.nodeIp == _this.nodeIp)&&(identical(other.nodeName, _this.nodeName) || other.nodeName == _this.nodeName)&&(identical(other.latencyMs, _this.latencyMs) || other.latencyMs == _this.latencyMs)&&(identical(other.direct, _this.direct) || other.direct == _this.direct)&&(identical(other.endpoint, _this.endpoint) || other.endpoint == _this.endpoint)&&(identical(other.derpRegionId, _this.derpRegionId) || other.derpRegionId == _this.derpRegionId)&&(identical(other.derpRegionCode, _this.derpRegionCode) || other.derpRegionCode == _this.derpRegionCode)&&(identical(other.peerRelay, _this.peerRelay) || other.peerRelay == _this.peerRelay)&&(identical(other.peerApiPort, _this.peerApiPort) || other.peerApiPort == _this.peerApiPort)&&(identical(other.err, _this.err) || other.err == _this.err));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TailscalePingResult;
  return Object.hash(runtimeType,_this.ip,_this.nodeIp,_this.nodeName,_this.latencyMs,_this.direct,_this.endpoint,_this.derpRegionId,_this.derpRegionCode,_this.peerRelay,_this.peerApiPort,_this.err);
}

@override
String toString() {
  final _this = this as TailscalePingResult;
  return 'TailscalePingResult(ip: ${_this.ip}, nodeIp: ${_this.nodeIp}, nodeName: ${_this.nodeName}, latencyMs: ${_this.latencyMs}, direct: ${_this.direct}, endpoint: ${_this.endpoint}, derpRegionId: ${_this.derpRegionId}, derpRegionCode: ${_this.derpRegionCode}, peerRelay: ${_this.peerRelay}, peerApiPort: ${_this.peerApiPort}, err: ${_this.err})';
}


}

/// @nodoc
abstract mixin class $TailscalePingResultCopyWith<$Res>  {
  factory $TailscalePingResultCopyWith(TailscalePingResult value, $Res Function(TailscalePingResult) _then) = _$TailscalePingResultCopyWithImpl;
@useResult
$Res call({
 String ip,@JsonKey(name: 'node-ip') String nodeIp,@JsonKey(name: 'node-name') String nodeName,@JsonKey(name: 'latency-ms') double latencyMs, bool direct, String endpoint,@JsonKey(name: 'derp-region-id') int derpRegionId,@JsonKey(name: 'derp-region-code') String derpRegionCode,@JsonKey(name: 'peer-relay') String peerRelay,@JsonKey(name: 'peer-api-port') int peerApiPort, String err
});




}
/// @nodoc
class _$TailscalePingResultCopyWithImpl<$Res>
    implements $TailscalePingResultCopyWith<$Res> {
  _$TailscalePingResultCopyWithImpl(this._self, this._then);

  final TailscalePingResult _self;
  final $Res Function(TailscalePingResult) _then;

/// Create a copy of TailscalePingResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ip = null,Object? nodeIp = null,Object? nodeName = null,Object? latencyMs = null,Object? direct = null,Object? endpoint = null,Object? derpRegionId = null,Object? derpRegionCode = null,Object? peerRelay = null,Object? peerApiPort = null,Object? err = null,}) {
  return _then(TailscalePingResult(
ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,nodeIp: null == nodeIp ? _self.nodeIp : nodeIp // ignore: cast_nullable_to_non_nullable
as String,nodeName: null == nodeName ? _self.nodeName : nodeName // ignore: cast_nullable_to_non_nullable
as String,latencyMs: null == latencyMs ? _self.latencyMs : latencyMs // ignore: cast_nullable_to_non_nullable
as double,direct: null == direct ? _self.direct : direct // ignore: cast_nullable_to_non_nullable
as bool,endpoint: null == endpoint ? _self.endpoint : endpoint // ignore: cast_nullable_to_non_nullable
as String,derpRegionId: null == derpRegionId ? _self.derpRegionId : derpRegionId // ignore: cast_nullable_to_non_nullable
as int,derpRegionCode: null == derpRegionCode ? _self.derpRegionCode : derpRegionCode // ignore: cast_nullable_to_non_nullable
as String,peerRelay: null == peerRelay ? _self.peerRelay : peerRelay // ignore: cast_nullable_to_non_nullable
as String,peerApiPort: null == peerApiPort ? _self.peerApiPort : peerApiPort // ignore: cast_nullable_to_non_nullable
as int,err: null == err ? _self.err : err // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TailscalePingResult].
extension TailscalePingResultPatterns on TailscalePingResult {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TailscalePingResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TailscalePingResult() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TailscalePingResult value)  $default,){
final _that = this;
switch (_that) {
case _TailscalePingResult():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TailscalePingResult value)?  $default,){
final _that = this;
switch (_that) {
case _TailscalePingResult() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ip, @JsonKey(name: 'node-ip')  String nodeIp, @JsonKey(name: 'node-name')  String nodeName, @JsonKey(name: 'latency-ms')  double latencyMs,  bool direct,  String endpoint, @JsonKey(name: 'derp-region-id')  int derpRegionId, @JsonKey(name: 'derp-region-code')  String derpRegionCode, @JsonKey(name: 'peer-relay')  String peerRelay, @JsonKey(name: 'peer-api-port')  int peerApiPort,  String err)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TailscalePingResult() when $default != null:
return $default(_that.ip,_that.nodeIp,_that.nodeName,_that.latencyMs,_that.direct,_that.endpoint,_that.derpRegionId,_that.derpRegionCode,_that.peerRelay,_that.peerApiPort,_that.err);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ip, @JsonKey(name: 'node-ip')  String nodeIp, @JsonKey(name: 'node-name')  String nodeName, @JsonKey(name: 'latency-ms')  double latencyMs,  bool direct,  String endpoint, @JsonKey(name: 'derp-region-id')  int derpRegionId, @JsonKey(name: 'derp-region-code')  String derpRegionCode, @JsonKey(name: 'peer-relay')  String peerRelay, @JsonKey(name: 'peer-api-port')  int peerApiPort,  String err)  $default,) {final _that = this;
switch (_that) {
case _TailscalePingResult():
return $default(_that.ip,_that.nodeIp,_that.nodeName,_that.latencyMs,_that.direct,_that.endpoint,_that.derpRegionId,_that.derpRegionCode,_that.peerRelay,_that.peerApiPort,_that.err);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ip, @JsonKey(name: 'node-ip')  String nodeIp, @JsonKey(name: 'node-name')  String nodeName, @JsonKey(name: 'latency-ms')  double latencyMs,  bool direct,  String endpoint, @JsonKey(name: 'derp-region-id')  int derpRegionId, @JsonKey(name: 'derp-region-code')  String derpRegionCode, @JsonKey(name: 'peer-relay')  String peerRelay, @JsonKey(name: 'peer-api-port')  int peerApiPort,  String err)?  $default,) {final _that = this;
switch (_that) {
case _TailscalePingResult() when $default != null:
return $default(_that.ip,_that.nodeIp,_that.nodeName,_that.latencyMs,_that.direct,_that.endpoint,_that.derpRegionId,_that.derpRegionCode,_that.peerRelay,_that.peerApiPort,_that.err);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TailscalePingResult implements TailscalePingResult {
  const _TailscalePingResult({this.ip = '', @JsonKey(name: 'node-ip') this.nodeIp = '', @JsonKey(name: 'node-name') this.nodeName = '', @JsonKey(name: 'latency-ms') this.latencyMs = 0, this.direct = false, this.endpoint = '', @JsonKey(name: 'derp-region-id') this.derpRegionId = 0, @JsonKey(name: 'derp-region-code') this.derpRegionCode = '', @JsonKey(name: 'peer-relay') this.peerRelay = '', @JsonKey(name: 'peer-api-port') this.peerApiPort = 0, this.err = ''});
  factory _TailscalePingResult.fromJson(Map<String, dynamic> json) => _$TailscalePingResultFromJson(json);

@override@JsonKey() final  String ip;
@override@JsonKey(name: 'node-ip') final  String nodeIp;
@override@JsonKey(name: 'node-name') final  String nodeName;
@override@JsonKey(name: 'latency-ms') final  double latencyMs;
@override@JsonKey() final  bool direct;
@override@JsonKey() final  String endpoint;
@override@JsonKey(name: 'derp-region-id') final  int derpRegionId;
@override@JsonKey(name: 'derp-region-code') final  String derpRegionCode;
@override@JsonKey(name: 'peer-relay') final  String peerRelay;
@override@JsonKey(name: 'peer-api-port') final  int peerApiPort;
@override@JsonKey() final  String err;

/// Create a copy of TailscalePingResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TailscalePingResultCopyWith<_TailscalePingResult> get copyWith => __$TailscalePingResultCopyWithImpl<_TailscalePingResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TailscalePingResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TailscalePingResult&&(identical(other.ip, ip) || other.ip == ip)&&(identical(other.nodeIp, nodeIp) || other.nodeIp == nodeIp)&&(identical(other.nodeName, nodeName) || other.nodeName == nodeName)&&(identical(other.latencyMs, latencyMs) || other.latencyMs == latencyMs)&&(identical(other.direct, direct) || other.direct == direct)&&(identical(other.endpoint, endpoint) || other.endpoint == endpoint)&&(identical(other.derpRegionId, derpRegionId) || other.derpRegionId == derpRegionId)&&(identical(other.derpRegionCode, derpRegionCode) || other.derpRegionCode == derpRegionCode)&&(identical(other.peerRelay, peerRelay) || other.peerRelay == peerRelay)&&(identical(other.peerApiPort, peerApiPort) || other.peerApiPort == peerApiPort)&&(identical(other.err, err) || other.err == err));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ip,nodeIp,nodeName,latencyMs,direct,endpoint,derpRegionId,derpRegionCode,peerRelay,peerApiPort,err);
}

@override
String toString() {
    return 'TailscalePingResult(ip: $ip, nodeIp: $nodeIp, nodeName: $nodeName, latencyMs: $latencyMs, direct: $direct, endpoint: $endpoint, derpRegionId: $derpRegionId, derpRegionCode: $derpRegionCode, peerRelay: $peerRelay, peerApiPort: $peerApiPort, err: $err)';
}


}

/// @nodoc
abstract mixin class _$TailscalePingResultCopyWith<$Res> implements $TailscalePingResultCopyWith<$Res> {
  factory _$TailscalePingResultCopyWith(_TailscalePingResult value, $Res Function(_TailscalePingResult) _then) = __$TailscalePingResultCopyWithImpl;
@override @useResult
$Res call({
 String ip,@JsonKey(name: 'node-ip') String nodeIp,@JsonKey(name: 'node-name') String nodeName,@JsonKey(name: 'latency-ms') double latencyMs, bool direct, String endpoint,@JsonKey(name: 'derp-region-id') int derpRegionId,@JsonKey(name: 'derp-region-code') String derpRegionCode,@JsonKey(name: 'peer-relay') String peerRelay,@JsonKey(name: 'peer-api-port') int peerApiPort, String err
});




}
/// @nodoc
class __$TailscalePingResultCopyWithImpl<$Res>
    implements _$TailscalePingResultCopyWith<$Res> {
  __$TailscalePingResultCopyWithImpl(this._self, this._then);

  final _TailscalePingResult _self;
  final $Res Function(_TailscalePingResult) _then;

/// Create a copy of TailscalePingResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ip = null,Object? nodeIp = null,Object? nodeName = null,Object? latencyMs = null,Object? direct = null,Object? endpoint = null,Object? derpRegionId = null,Object? derpRegionCode = null,Object? peerRelay = null,Object? peerApiPort = null,Object? err = null,}) {
  return _then(_TailscalePingResult(
ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,nodeIp: null == nodeIp ? _self.nodeIp : nodeIp // ignore: cast_nullable_to_non_nullable
as String,nodeName: null == nodeName ? _self.nodeName : nodeName // ignore: cast_nullable_to_non_nullable
as String,latencyMs: null == latencyMs ? _self.latencyMs : latencyMs // ignore: cast_nullable_to_non_nullable
as double,direct: null == direct ? _self.direct : direct // ignore: cast_nullable_to_non_nullable
as bool,endpoint: null == endpoint ? _self.endpoint : endpoint // ignore: cast_nullable_to_non_nullable
as String,derpRegionId: null == derpRegionId ? _self.derpRegionId : derpRegionId // ignore: cast_nullable_to_non_nullable
as int,derpRegionCode: null == derpRegionCode ? _self.derpRegionCode : derpRegionCode // ignore: cast_nullable_to_non_nullable
as String,peerRelay: null == peerRelay ? _self.peerRelay : peerRelay // ignore: cast_nullable_to_non_nullable
as String,peerApiPort: null == peerApiPort ? _self.peerApiPort : peerApiPort // ignore: cast_nullable_to_non_nullable
as int,err: null == err ? _self.err : err // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
