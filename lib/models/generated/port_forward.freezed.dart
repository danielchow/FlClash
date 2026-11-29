// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../port_forward.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PortForward {

 String get id; String get name; bool get enable; PortForwardNetwork get network;@JsonKey(name: 'listen-host') String get listenHost;@JsonKey(name: 'listen-port') int get listenPort;@JsonKey(name: 'target-host') String get targetHost;@JsonKey(name: 'target-port') int get targetPort; String get proxy;
/// Create a copy of PortForward
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PortForwardCopyWith<PortForward> get copyWith => _$PortForwardCopyWithImpl<PortForward>(this as PortForward, _$identity);

  /// Serializes this PortForward to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PortForward;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PortForward&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.enable, _this.enable) || other.enable == _this.enable)&&(identical(other.network, _this.network) || other.network == _this.network)&&(identical(other.listenHost, _this.listenHost) || other.listenHost == _this.listenHost)&&(identical(other.listenPort, _this.listenPort) || other.listenPort == _this.listenPort)&&(identical(other.targetHost, _this.targetHost) || other.targetHost == _this.targetHost)&&(identical(other.targetPort, _this.targetPort) || other.targetPort == _this.targetPort)&&(identical(other.proxy, _this.proxy) || other.proxy == _this.proxy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PortForward;
  return Object.hash(runtimeType,_this.id,_this.name,_this.enable,_this.network,_this.listenHost,_this.listenPort,_this.targetHost,_this.targetPort,_this.proxy);
}

@override
String toString() {
  final _this = this as PortForward;
  return 'PortForward(id: ${_this.id}, name: ${_this.name}, enable: ${_this.enable}, network: ${_this.network}, listenHost: ${_this.listenHost}, listenPort: ${_this.listenPort}, targetHost: ${_this.targetHost}, targetPort: ${_this.targetPort}, proxy: ${_this.proxy})';
}


}

/// @nodoc
abstract mixin class $PortForwardCopyWith<$Res>  {
  factory $PortForwardCopyWith(PortForward value, $Res Function(PortForward) _then) = _$PortForwardCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool enable, PortForwardNetwork network,@JsonKey(name: 'listen-host') String listenHost,@JsonKey(name: 'listen-port') int listenPort,@JsonKey(name: 'target-host') String targetHost,@JsonKey(name: 'target-port') int targetPort, String proxy
});




}
/// @nodoc
class _$PortForwardCopyWithImpl<$Res>
    implements $PortForwardCopyWith<$Res> {
  _$PortForwardCopyWithImpl(this._self, this._then);

  final PortForward _self;
  final $Res Function(PortForward) _then;

/// Create a copy of PortForward
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? enable = null,Object? network = null,Object? listenHost = null,Object? listenPort = null,Object? targetHost = null,Object? targetPort = null,Object? proxy = null,}) {
  return _then(PortForward(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as PortForwardNetwork,listenHost: null == listenHost ? _self.listenHost : listenHost // ignore: cast_nullable_to_non_nullable
as String,listenPort: null == listenPort ? _self.listenPort : listenPort // ignore: cast_nullable_to_non_nullable
as int,targetHost: null == targetHost ? _self.targetHost : targetHost // ignore: cast_nullable_to_non_nullable
as String,targetPort: null == targetPort ? _self.targetPort : targetPort // ignore: cast_nullable_to_non_nullable
as int,proxy: null == proxy ? _self.proxy : proxy // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PortForward].
extension PortForwardPatterns on PortForward {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PortForward value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PortForward() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PortForward value)  $default,){
final _that = this;
switch (_that) {
case _PortForward():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PortForward value)?  $default,){
final _that = this;
switch (_that) {
case _PortForward() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool enable,  PortForwardNetwork network, @JsonKey(name: 'listen-host')  String listenHost, @JsonKey(name: 'listen-port')  int listenPort, @JsonKey(name: 'target-host')  String targetHost, @JsonKey(name: 'target-port')  int targetPort,  String proxy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PortForward() when $default != null:
return $default(_that.id,_that.name,_that.enable,_that.network,_that.listenHost,_that.listenPort,_that.targetHost,_that.targetPort,_that.proxy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool enable,  PortForwardNetwork network, @JsonKey(name: 'listen-host')  String listenHost, @JsonKey(name: 'listen-port')  int listenPort, @JsonKey(name: 'target-host')  String targetHost, @JsonKey(name: 'target-port')  int targetPort,  String proxy)  $default,) {final _that = this;
switch (_that) {
case _PortForward():
return $default(_that.id,_that.name,_that.enable,_that.network,_that.listenHost,_that.listenPort,_that.targetHost,_that.targetPort,_that.proxy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool enable,  PortForwardNetwork network, @JsonKey(name: 'listen-host')  String listenHost, @JsonKey(name: 'listen-port')  int listenPort, @JsonKey(name: 'target-host')  String targetHost, @JsonKey(name: 'target-port')  int targetPort,  String proxy)?  $default,) {final _that = this;
switch (_that) {
case _PortForward() when $default != null:
return $default(_that.id,_that.name,_that.enable,_that.network,_that.listenHost,_that.listenPort,_that.targetHost,_that.targetPort,_that.proxy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PortForward implements PortForward {
  const _PortForward({required this.id, this.name = '', this.enable = true, this.network = PortForwardNetwork.tcp, @JsonKey(name: 'listen-host') this.listenHost = localhost, @JsonKey(name: 'listen-port') required this.listenPort, @JsonKey(name: 'target-host') required this.targetHost, @JsonKey(name: 'target-port') required this.targetPort, this.proxy = ''});
  factory _PortForward.fromJson(Map<String, dynamic> json) => _$PortForwardFromJson(json);

@override final  String id;
@override@JsonKey() final  String name;
@override@JsonKey() final  bool enable;
@override@JsonKey() final  PortForwardNetwork network;
@override@JsonKey(name: 'listen-host') final  String listenHost;
@override@JsonKey(name: 'listen-port') final  int listenPort;
@override@JsonKey(name: 'target-host') final  String targetHost;
@override@JsonKey(name: 'target-port') final  int targetPort;
@override@JsonKey() final  String proxy;

/// Create a copy of PortForward
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PortForwardCopyWith<_PortForward> get copyWith => __$PortForwardCopyWithImpl<_PortForward>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PortForwardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PortForward&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.enable, enable) || other.enable == enable)&&(identical(other.network, network) || other.network == network)&&(identical(other.listenHost, listenHost) || other.listenHost == listenHost)&&(identical(other.listenPort, listenPort) || other.listenPort == listenPort)&&(identical(other.targetHost, targetHost) || other.targetHost == targetHost)&&(identical(other.targetPort, targetPort) || other.targetPort == targetPort)&&(identical(other.proxy, proxy) || other.proxy == proxy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,enable,network,listenHost,listenPort,targetHost,targetPort,proxy);
}

@override
String toString() {
    return 'PortForward(id: $id, name: $name, enable: $enable, network: $network, listenHost: $listenHost, listenPort: $listenPort, targetHost: $targetHost, targetPort: $targetPort, proxy: $proxy)';
}


}

/// @nodoc
abstract mixin class _$PortForwardCopyWith<$Res> implements $PortForwardCopyWith<$Res> {
  factory _$PortForwardCopyWith(_PortForward value, $Res Function(_PortForward) _then) = __$PortForwardCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool enable, PortForwardNetwork network,@JsonKey(name: 'listen-host') String listenHost,@JsonKey(name: 'listen-port') int listenPort,@JsonKey(name: 'target-host') String targetHost,@JsonKey(name: 'target-port') int targetPort, String proxy
});




}
/// @nodoc
class __$PortForwardCopyWithImpl<$Res>
    implements _$PortForwardCopyWith<$Res> {
  __$PortForwardCopyWithImpl(this._self, this._then);

  final _PortForward _self;
  final $Res Function(_PortForward) _then;

/// Create a copy of PortForward
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? enable = null,Object? network = null,Object? listenHost = null,Object? listenPort = null,Object? targetHost = null,Object? targetPort = null,Object? proxy = null,}) {
  return _then(_PortForward(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enable: null == enable ? _self.enable : enable // ignore: cast_nullable_to_non_nullable
as bool,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as PortForwardNetwork,listenHost: null == listenHost ? _self.listenHost : listenHost // ignore: cast_nullable_to_non_nullable
as String,listenPort: null == listenPort ? _self.listenPort : listenPort // ignore: cast_nullable_to_non_nullable
as int,targetHost: null == targetHost ? _self.targetHost : targetHost // ignore: cast_nullable_to_non_nullable
as String,targetPort: null == targetPort ? _self.targetPort : targetPort // ignore: cast_nullable_to_non_nullable
as int,proxy: null == proxy ? _self.proxy : proxy // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PortForwardStatus {

 String get id; PortForwardState get state;@JsonKey(name: 'bound-address') String get boundAddress; String get error;@JsonKey(name: 'active-connections') int get activeConnections;@JsonKey(name: 'total-connections') int get totalConnections; int get upload; int get download;
/// Create a copy of PortForwardStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PortForwardStatusCopyWith<PortForwardStatus> get copyWith => _$PortForwardStatusCopyWithImpl<PortForwardStatus>(this as PortForwardStatus, _$identity);

  /// Serializes this PortForwardStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PortForwardStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PortForwardStatus&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.boundAddress, _this.boundAddress) || other.boundAddress == _this.boundAddress)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.activeConnections, _this.activeConnections) || other.activeConnections == _this.activeConnections)&&(identical(other.totalConnections, _this.totalConnections) || other.totalConnections == _this.totalConnections)&&(identical(other.upload, _this.upload) || other.upload == _this.upload)&&(identical(other.download, _this.download) || other.download == _this.download));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PortForwardStatus;
  return Object.hash(runtimeType,_this.id,_this.state,_this.boundAddress,_this.error,_this.activeConnections,_this.totalConnections,_this.upload,_this.download);
}

@override
String toString() {
  final _this = this as PortForwardStatus;
  return 'PortForwardStatus(id: ${_this.id}, state: ${_this.state}, boundAddress: ${_this.boundAddress}, error: ${_this.error}, activeConnections: ${_this.activeConnections}, totalConnections: ${_this.totalConnections}, upload: ${_this.upload}, download: ${_this.download})';
}


}

/// @nodoc
abstract mixin class $PortForwardStatusCopyWith<$Res>  {
  factory $PortForwardStatusCopyWith(PortForwardStatus value, $Res Function(PortForwardStatus) _then) = _$PortForwardStatusCopyWithImpl;
@useResult
$Res call({
 String id, PortForwardState state,@JsonKey(name: 'bound-address') String boundAddress, String error,@JsonKey(name: 'active-connections') int activeConnections,@JsonKey(name: 'total-connections') int totalConnections, int upload, int download
});




}
/// @nodoc
class _$PortForwardStatusCopyWithImpl<$Res>
    implements $PortForwardStatusCopyWith<$Res> {
  _$PortForwardStatusCopyWithImpl(this._self, this._then);

  final PortForwardStatus _self;
  final $Res Function(PortForwardStatus) _then;

/// Create a copy of PortForwardStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? state = null,Object? boundAddress = null,Object? error = null,Object? activeConnections = null,Object? totalConnections = null,Object? upload = null,Object? download = null,}) {
  return _then(PortForwardStatus(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as PortForwardState,boundAddress: null == boundAddress ? _self.boundAddress : boundAddress // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,activeConnections: null == activeConnections ? _self.activeConnections : activeConnections // ignore: cast_nullable_to_non_nullable
as int,totalConnections: null == totalConnections ? _self.totalConnections : totalConnections // ignore: cast_nullable_to_non_nullable
as int,upload: null == upload ? _self.upload : upload // ignore: cast_nullable_to_non_nullable
as int,download: null == download ? _self.download : download // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PortForwardStatus].
extension PortForwardStatusPatterns on PortForwardStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PortForwardStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PortForwardStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PortForwardStatus value)  $default,){
final _that = this;
switch (_that) {
case _PortForwardStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PortForwardStatus value)?  $default,){
final _that = this;
switch (_that) {
case _PortForwardStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  PortForwardState state, @JsonKey(name: 'bound-address')  String boundAddress,  String error, @JsonKey(name: 'active-connections')  int activeConnections, @JsonKey(name: 'total-connections')  int totalConnections,  int upload,  int download)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PortForwardStatus() when $default != null:
return $default(_that.id,_that.state,_that.boundAddress,_that.error,_that.activeConnections,_that.totalConnections,_that.upload,_that.download);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  PortForwardState state, @JsonKey(name: 'bound-address')  String boundAddress,  String error, @JsonKey(name: 'active-connections')  int activeConnections, @JsonKey(name: 'total-connections')  int totalConnections,  int upload,  int download)  $default,) {final _that = this;
switch (_that) {
case _PortForwardStatus():
return $default(_that.id,_that.state,_that.boundAddress,_that.error,_that.activeConnections,_that.totalConnections,_that.upload,_that.download);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  PortForwardState state, @JsonKey(name: 'bound-address')  String boundAddress,  String error, @JsonKey(name: 'active-connections')  int activeConnections, @JsonKey(name: 'total-connections')  int totalConnections,  int upload,  int download)?  $default,) {final _that = this;
switch (_that) {
case _PortForwardStatus() when $default != null:
return $default(_that.id,_that.state,_that.boundAddress,_that.error,_that.activeConnections,_that.totalConnections,_that.upload,_that.download);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PortForwardStatus implements PortForwardStatus {
  const _PortForwardStatus({required this.id, this.state = PortForwardState.stopped, @JsonKey(name: 'bound-address') this.boundAddress = '', this.error = '', @JsonKey(name: 'active-connections') this.activeConnections = 0, @JsonKey(name: 'total-connections') this.totalConnections = 0, this.upload = 0, this.download = 0});
  factory _PortForwardStatus.fromJson(Map<String, dynamic> json) => _$PortForwardStatusFromJson(json);

@override final  String id;
@override@JsonKey() final  PortForwardState state;
@override@JsonKey(name: 'bound-address') final  String boundAddress;
@override@JsonKey() final  String error;
@override@JsonKey(name: 'active-connections') final  int activeConnections;
@override@JsonKey(name: 'total-connections') final  int totalConnections;
@override@JsonKey() final  int upload;
@override@JsonKey() final  int download;

/// Create a copy of PortForwardStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PortForwardStatusCopyWith<_PortForwardStatus> get copyWith => __$PortForwardStatusCopyWithImpl<_PortForwardStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PortForwardStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PortForwardStatus&&(identical(other.id, id) || other.id == id)&&(identical(other.state, state) || other.state == state)&&(identical(other.boundAddress, boundAddress) || other.boundAddress == boundAddress)&&(identical(other.error, error) || other.error == error)&&(identical(other.activeConnections, activeConnections) || other.activeConnections == activeConnections)&&(identical(other.totalConnections, totalConnections) || other.totalConnections == totalConnections)&&(identical(other.upload, upload) || other.upload == upload)&&(identical(other.download, download) || other.download == download));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,state,boundAddress,error,activeConnections,totalConnections,upload,download);
}

@override
String toString() {
    return 'PortForwardStatus(id: $id, state: $state, boundAddress: $boundAddress, error: $error, activeConnections: $activeConnections, totalConnections: $totalConnections, upload: $upload, download: $download)';
}


}

/// @nodoc
abstract mixin class _$PortForwardStatusCopyWith<$Res> implements $PortForwardStatusCopyWith<$Res> {
  factory _$PortForwardStatusCopyWith(_PortForwardStatus value, $Res Function(_PortForwardStatus) _then) = __$PortForwardStatusCopyWithImpl;
@override @useResult
$Res call({
 String id, PortForwardState state,@JsonKey(name: 'bound-address') String boundAddress, String error,@JsonKey(name: 'active-connections') int activeConnections,@JsonKey(name: 'total-connections') int totalConnections, int upload, int download
});




}
/// @nodoc
class __$PortForwardStatusCopyWithImpl<$Res>
    implements _$PortForwardStatusCopyWith<$Res> {
  __$PortForwardStatusCopyWithImpl(this._self, this._then);

  final _PortForwardStatus _self;
  final $Res Function(_PortForwardStatus) _then;

/// Create a copy of PortForwardStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? state = null,Object? boundAddress = null,Object? error = null,Object? activeConnections = null,Object? totalConnections = null,Object? upload = null,Object? download = null,}) {
  return _then(_PortForwardStatus(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as PortForwardState,boundAddress: null == boundAddress ? _self.boundAddress : boundAddress // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,activeConnections: null == activeConnections ? _self.activeConnections : activeConnections // ignore: cast_nullable_to_non_nullable
as int,totalConnections: null == totalConnections ? _self.totalConnections : totalConnections // ignore: cast_nullable_to_non_nullable
as int,upload: null == upload ? _self.upload : upload // ignore: cast_nullable_to_non_nullable
as int,download: null == download ? _self.download : download // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ProfileTunnelInfo {

 List<String> get network; String get address; String get target; String get proxy;
/// Create a copy of ProfileTunnelInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileTunnelInfoCopyWith<ProfileTunnelInfo> get copyWith => _$ProfileTunnelInfoCopyWithImpl<ProfileTunnelInfo>(this as ProfileTunnelInfo, _$identity);

  /// Serializes this ProfileTunnelInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProfileTunnelInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileTunnelInfo&&const DeepCollectionEquality().equals(other.network, _this.network)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.proxy, _this.proxy) || other.proxy == _this.proxy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProfileTunnelInfo;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.network),_this.address,_this.target,_this.proxy);
}

@override
String toString() {
  final _this = this as ProfileTunnelInfo;
  return 'ProfileTunnelInfo(network: ${_this.network}, address: ${_this.address}, target: ${_this.target}, proxy: ${_this.proxy})';
}


}

/// @nodoc
abstract mixin class $ProfileTunnelInfoCopyWith<$Res>  {
  factory $ProfileTunnelInfoCopyWith(ProfileTunnelInfo value, $Res Function(ProfileTunnelInfo) _then) = _$ProfileTunnelInfoCopyWithImpl;
@useResult
$Res call({
 List<String> network, String address, String target, String proxy
});




}
/// @nodoc
class _$ProfileTunnelInfoCopyWithImpl<$Res>
    implements $ProfileTunnelInfoCopyWith<$Res> {
  _$ProfileTunnelInfoCopyWithImpl(this._self, this._then);

  final ProfileTunnelInfo _self;
  final $Res Function(ProfileTunnelInfo) _then;

/// Create a copy of ProfileTunnelInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? network = null,Object? address = null,Object? target = null,Object? proxy = null,}) {
  return _then(ProfileTunnelInfo(
network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as List<String>,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,proxy: null == proxy ? _self.proxy : proxy // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileTunnelInfo].
extension ProfileTunnelInfoPatterns on ProfileTunnelInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileTunnelInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileTunnelInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileTunnelInfo value)  $default,){
final _that = this;
switch (_that) {
case _ProfileTunnelInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileTunnelInfo value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileTunnelInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> network,  String address,  String target,  String proxy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileTunnelInfo() when $default != null:
return $default(_that.network,_that.address,_that.target,_that.proxy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> network,  String address,  String target,  String proxy)  $default,) {final _that = this;
switch (_that) {
case _ProfileTunnelInfo():
return $default(_that.network,_that.address,_that.target,_that.proxy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> network,  String address,  String target,  String proxy)?  $default,) {final _that = this;
switch (_that) {
case _ProfileTunnelInfo() when $default != null:
return $default(_that.network,_that.address,_that.target,_that.proxy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProfileTunnelInfo implements ProfileTunnelInfo {
  const _ProfileTunnelInfo({ List<String> network = const [], this.address = '', this.target = '', this.proxy = ''}): _network = network;
  factory _ProfileTunnelInfo.fromJson(Map<String, dynamic> json) => _$ProfileTunnelInfoFromJson(json);

 final  List<String> _network;
@override@JsonKey() List<String> get network {
  if (_network is EqualUnmodifiableListView) return _network;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_network);
}

@override@JsonKey() final  String address;
@override@JsonKey() final  String target;
@override@JsonKey() final  String proxy;

/// Create a copy of ProfileTunnelInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileTunnelInfoCopyWith<_ProfileTunnelInfo> get copyWith => __$ProfileTunnelInfoCopyWithImpl<_ProfileTunnelInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileTunnelInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileTunnelInfo&&const DeepCollectionEquality().equals(other.network, _network)&&(identical(other.address, address) || other.address == address)&&(identical(other.target, target) || other.target == target)&&(identical(other.proxy, proxy) || other.proxy == proxy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_network),address,target,proxy);
}

@override
String toString() {
    return 'ProfileTunnelInfo(network: $network, address: $address, target: $target, proxy: $proxy)';
}


}

/// @nodoc
abstract mixin class _$ProfileTunnelInfoCopyWith<$Res> implements $ProfileTunnelInfoCopyWith<$Res> {
  factory _$ProfileTunnelInfoCopyWith(_ProfileTunnelInfo value, $Res Function(_ProfileTunnelInfo) _then) = __$ProfileTunnelInfoCopyWithImpl;
@override @useResult
$Res call({
 List<String> network, String address, String target, String proxy
});




}
/// @nodoc
class __$ProfileTunnelInfoCopyWithImpl<$Res>
    implements _$ProfileTunnelInfoCopyWith<$Res> {
  __$ProfileTunnelInfoCopyWithImpl(this._self, this._then);

  final _ProfileTunnelInfo _self;
  final $Res Function(_ProfileTunnelInfo) _then;

/// Create a copy of ProfileTunnelInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? network = null,Object? address = null,Object? target = null,Object? proxy = null,}) {
  return _then(_ProfileTunnelInfo(
network: null == network ? _self._network : network // ignore: cast_nullable_to_non_nullable
as List<String>,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,proxy: null == proxy ? _self.proxy : proxy // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PortForwardSnapshot {

 List<PortForwardStatus> get managed;@JsonKey(name: 'profile-tunnels') List<ProfileTunnelInfo> get profileTunnels; bool get running;
/// Create a copy of PortForwardSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PortForwardSnapshotCopyWith<PortForwardSnapshot> get copyWith => _$PortForwardSnapshotCopyWithImpl<PortForwardSnapshot>(this as PortForwardSnapshot, _$identity);

  /// Serializes this PortForwardSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PortForwardSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PortForwardSnapshot&&const DeepCollectionEquality().equals(other.managed, _this.managed)&&const DeepCollectionEquality().equals(other.profileTunnels, _this.profileTunnels)&&(identical(other.running, _this.running) || other.running == _this.running));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PortForwardSnapshot;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.managed),const DeepCollectionEquality().hash(_this.profileTunnels),_this.running);
}

@override
String toString() {
  final _this = this as PortForwardSnapshot;
  return 'PortForwardSnapshot(managed: ${_this.managed}, profileTunnels: ${_this.profileTunnels}, running: ${_this.running})';
}


}

/// @nodoc
abstract mixin class $PortForwardSnapshotCopyWith<$Res>  {
  factory $PortForwardSnapshotCopyWith(PortForwardSnapshot value, $Res Function(PortForwardSnapshot) _then) = _$PortForwardSnapshotCopyWithImpl;
@useResult
$Res call({
 List<PortForwardStatus> managed,@JsonKey(name: 'profile-tunnels') List<ProfileTunnelInfo> profileTunnels, bool running
});




}
/// @nodoc
class _$PortForwardSnapshotCopyWithImpl<$Res>
    implements $PortForwardSnapshotCopyWith<$Res> {
  _$PortForwardSnapshotCopyWithImpl(this._self, this._then);

  final PortForwardSnapshot _self;
  final $Res Function(PortForwardSnapshot) _then;

/// Create a copy of PortForwardSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? managed = null,Object? profileTunnels = null,Object? running = null,}) {
  return _then(PortForwardSnapshot(
managed: null == managed ? _self.managed : managed // ignore: cast_nullable_to_non_nullable
as List<PortForwardStatus>,profileTunnels: null == profileTunnels ? _self.profileTunnels : profileTunnels // ignore: cast_nullable_to_non_nullable
as List<ProfileTunnelInfo>,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PortForwardSnapshot].
extension PortForwardSnapshotPatterns on PortForwardSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PortForwardSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PortForwardSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PortForwardSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _PortForwardSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PortForwardSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _PortForwardSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PortForwardStatus> managed, @JsonKey(name: 'profile-tunnels')  List<ProfileTunnelInfo> profileTunnels,  bool running)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PortForwardSnapshot() when $default != null:
return $default(_that.managed,_that.profileTunnels,_that.running);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PortForwardStatus> managed, @JsonKey(name: 'profile-tunnels')  List<ProfileTunnelInfo> profileTunnels,  bool running)  $default,) {final _that = this;
switch (_that) {
case _PortForwardSnapshot():
return $default(_that.managed,_that.profileTunnels,_that.running);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PortForwardStatus> managed, @JsonKey(name: 'profile-tunnels')  List<ProfileTunnelInfo> profileTunnels,  bool running)?  $default,) {final _that = this;
switch (_that) {
case _PortForwardSnapshot() when $default != null:
return $default(_that.managed,_that.profileTunnels,_that.running);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PortForwardSnapshot implements PortForwardSnapshot {
  const _PortForwardSnapshot({ List<PortForwardStatus> managed = const [], @JsonKey(name: 'profile-tunnels')  List<ProfileTunnelInfo> profileTunnels = const [], this.running = false}): _managed = managed,_profileTunnels = profileTunnels;
  factory _PortForwardSnapshot.fromJson(Map<String, dynamic> json) => _$PortForwardSnapshotFromJson(json);

 final  List<PortForwardStatus> _managed;
@override@JsonKey() List<PortForwardStatus> get managed {
  if (_managed is EqualUnmodifiableListView) return _managed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_managed);
}

 final  List<ProfileTunnelInfo> _profileTunnels;
@override@JsonKey(name: 'profile-tunnels') List<ProfileTunnelInfo> get profileTunnels {
  if (_profileTunnels is EqualUnmodifiableListView) return _profileTunnels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_profileTunnels);
}

@override@JsonKey() final  bool running;

/// Create a copy of PortForwardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PortForwardSnapshotCopyWith<_PortForwardSnapshot> get copyWith => __$PortForwardSnapshotCopyWithImpl<_PortForwardSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PortForwardSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PortForwardSnapshot&&const DeepCollectionEquality().equals(other.managed, _managed)&&const DeepCollectionEquality().equals(other.profileTunnels, _profileTunnels)&&(identical(other.running, running) || other.running == running));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_managed),const DeepCollectionEquality().hash(_profileTunnels),running);
}

@override
String toString() {
    return 'PortForwardSnapshot(managed: $managed, profileTunnels: $profileTunnels, running: $running)';
}


}

/// @nodoc
abstract mixin class _$PortForwardSnapshotCopyWith<$Res> implements $PortForwardSnapshotCopyWith<$Res> {
  factory _$PortForwardSnapshotCopyWith(_PortForwardSnapshot value, $Res Function(_PortForwardSnapshot) _then) = __$PortForwardSnapshotCopyWithImpl;
@override @useResult
$Res call({
 List<PortForwardStatus> managed,@JsonKey(name: 'profile-tunnels') List<ProfileTunnelInfo> profileTunnels, bool running
});




}
/// @nodoc
class __$PortForwardSnapshotCopyWithImpl<$Res>
    implements _$PortForwardSnapshotCopyWith<$Res> {
  __$PortForwardSnapshotCopyWithImpl(this._self, this._then);

  final _PortForwardSnapshot _self;
  final $Res Function(_PortForwardSnapshot) _then;

/// Create a copy of PortForwardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? managed = null,Object? profileTunnels = null,Object? running = null,}) {
  return _then(_PortForwardSnapshot(
managed: null == managed ? _self._managed : managed // ignore: cast_nullable_to_non_nullable
as List<PortForwardStatus>,profileTunnels: null == profileTunnels ? _self._profileTunnels : profileTunnels // ignore: cast_nullable_to_non_nullable
as List<ProfileTunnelInfo>,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PortForwardTestResult {

 bool get ok;@JsonKey(name: 'latency-ms') double get latencyMs;@JsonKey(name: 'resolved-proxy') String get resolvedProxy; String get error;
/// Create a copy of PortForwardTestResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PortForwardTestResultCopyWith<PortForwardTestResult> get copyWith => _$PortForwardTestResultCopyWithImpl<PortForwardTestResult>(this as PortForwardTestResult, _$identity);

  /// Serializes this PortForwardTestResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PortForwardTestResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PortForwardTestResult&&(identical(other.ok, _this.ok) || other.ok == _this.ok)&&(identical(other.latencyMs, _this.latencyMs) || other.latencyMs == _this.latencyMs)&&(identical(other.resolvedProxy, _this.resolvedProxy) || other.resolvedProxy == _this.resolvedProxy)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PortForwardTestResult;
  return Object.hash(runtimeType,_this.ok,_this.latencyMs,_this.resolvedProxy,_this.error);
}

@override
String toString() {
  final _this = this as PortForwardTestResult;
  return 'PortForwardTestResult(ok: ${_this.ok}, latencyMs: ${_this.latencyMs}, resolvedProxy: ${_this.resolvedProxy}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $PortForwardTestResultCopyWith<$Res>  {
  factory $PortForwardTestResultCopyWith(PortForwardTestResult value, $Res Function(PortForwardTestResult) _then) = _$PortForwardTestResultCopyWithImpl;
@useResult
$Res call({
 bool ok,@JsonKey(name: 'latency-ms') double latencyMs,@JsonKey(name: 'resolved-proxy') String resolvedProxy, String error
});




}
/// @nodoc
class _$PortForwardTestResultCopyWithImpl<$Res>
    implements $PortForwardTestResultCopyWith<$Res> {
  _$PortForwardTestResultCopyWithImpl(this._self, this._then);

  final PortForwardTestResult _self;
  final $Res Function(PortForwardTestResult) _then;

/// Create a copy of PortForwardTestResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ok = null,Object? latencyMs = null,Object? resolvedProxy = null,Object? error = null,}) {
  return _then(PortForwardTestResult(
ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,latencyMs: null == latencyMs ? _self.latencyMs : latencyMs // ignore: cast_nullable_to_non_nullable
as double,resolvedProxy: null == resolvedProxy ? _self.resolvedProxy : resolvedProxy // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PortForwardTestResult].
extension PortForwardTestResultPatterns on PortForwardTestResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PortForwardTestResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PortForwardTestResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PortForwardTestResult value)  $default,){
final _that = this;
switch (_that) {
case _PortForwardTestResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PortForwardTestResult value)?  $default,){
final _that = this;
switch (_that) {
case _PortForwardTestResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool ok, @JsonKey(name: 'latency-ms')  double latencyMs, @JsonKey(name: 'resolved-proxy')  String resolvedProxy,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PortForwardTestResult() when $default != null:
return $default(_that.ok,_that.latencyMs,_that.resolvedProxy,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool ok, @JsonKey(name: 'latency-ms')  double latencyMs, @JsonKey(name: 'resolved-proxy')  String resolvedProxy,  String error)  $default,) {final _that = this;
switch (_that) {
case _PortForwardTestResult():
return $default(_that.ok,_that.latencyMs,_that.resolvedProxy,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool ok, @JsonKey(name: 'latency-ms')  double latencyMs, @JsonKey(name: 'resolved-proxy')  String resolvedProxy,  String error)?  $default,) {final _that = this;
switch (_that) {
case _PortForwardTestResult() when $default != null:
return $default(_that.ok,_that.latencyMs,_that.resolvedProxy,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PortForwardTestResult implements PortForwardTestResult {
  const _PortForwardTestResult({this.ok = false, @JsonKey(name: 'latency-ms') this.latencyMs = 0, @JsonKey(name: 'resolved-proxy') this.resolvedProxy = '', this.error = ''});
  factory _PortForwardTestResult.fromJson(Map<String, dynamic> json) => _$PortForwardTestResultFromJson(json);

@override@JsonKey() final  bool ok;
@override@JsonKey(name: 'latency-ms') final  double latencyMs;
@override@JsonKey(name: 'resolved-proxy') final  String resolvedProxy;
@override@JsonKey() final  String error;

/// Create a copy of PortForwardTestResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PortForwardTestResultCopyWith<_PortForwardTestResult> get copyWith => __$PortForwardTestResultCopyWithImpl<_PortForwardTestResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PortForwardTestResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PortForwardTestResult&&(identical(other.ok, ok) || other.ok == ok)&&(identical(other.latencyMs, latencyMs) || other.latencyMs == latencyMs)&&(identical(other.resolvedProxy, resolvedProxy) || other.resolvedProxy == resolvedProxy)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ok,latencyMs,resolvedProxy,error);
}

@override
String toString() {
    return 'PortForwardTestResult(ok: $ok, latencyMs: $latencyMs, resolvedProxy: $resolvedProxy, error: $error)';
}


}

/// @nodoc
abstract mixin class _$PortForwardTestResultCopyWith<$Res> implements $PortForwardTestResultCopyWith<$Res> {
  factory _$PortForwardTestResultCopyWith(_PortForwardTestResult value, $Res Function(_PortForwardTestResult) _then) = __$PortForwardTestResultCopyWithImpl;
@override @useResult
$Res call({
 bool ok,@JsonKey(name: 'latency-ms') double latencyMs,@JsonKey(name: 'resolved-proxy') String resolvedProxy, String error
});




}
/// @nodoc
class __$PortForwardTestResultCopyWithImpl<$Res>
    implements _$PortForwardTestResultCopyWith<$Res> {
  __$PortForwardTestResultCopyWithImpl(this._self, this._then);

  final _PortForwardTestResult _self;
  final $Res Function(_PortForwardTestResult) _then;

/// Create a copy of PortForwardTestResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ok = null,Object? latencyMs = null,Object? resolvedProxy = null,Object? error = null,}) {
  return _then(_PortForwardTestResult(
ok: null == ok ? _self.ok : ok // ignore: cast_nullable_to_non_nullable
as bool,latencyMs: null == latencyMs ? _self.latencyMs : latencyMs // ignore: cast_nullable_to_non_nullable
as double,resolvedProxy: null == resolvedProxy ? _self.resolvedProxy : resolvedProxy // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
