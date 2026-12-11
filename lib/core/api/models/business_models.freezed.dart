// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'business_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TerminalResponse {

 String? get id; String? get tid; String? get serialNumber; String? get model; String? get label; String? get status;@LenientBool() bool? get instantSettlement; String? get activatedAt; String? get lastHeartbeat;@LenientNum() num? get todaySales;@LenientInt() int? get todayTransactions;// Terminal health (backend verdict + raw telemetry from heartbeats).
 String? get connectivity; String? get health; List<String> get healthReasons;@LenientInt() int? get batteryPercent;@LenientBool() bool? get charging; String? get connectionType;@LenientInt() int? get signal; String? get printerStatus; String? get appVersion;/// What Pokopay charges on this terminal; null on backends that don't
/// send it yet.
 TerminalFees? get fees;
/// Create a copy of TerminalResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TerminalResponseCopyWith<TerminalResponse> get copyWith => _$TerminalResponseCopyWithImpl<TerminalResponse>(this as TerminalResponse, _$identity);

  /// Serializes this TerminalResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TerminalResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.tid, tid) || other.tid == tid)&&(identical(other.serialNumber, serialNumber) || other.serialNumber == serialNumber)&&(identical(other.model, model) || other.model == model)&&(identical(other.label, label) || other.label == label)&&(identical(other.status, status) || other.status == status)&&(identical(other.instantSettlement, instantSettlement) || other.instantSettlement == instantSettlement)&&(identical(other.activatedAt, activatedAt) || other.activatedAt == activatedAt)&&(identical(other.lastHeartbeat, lastHeartbeat) || other.lastHeartbeat == lastHeartbeat)&&(identical(other.todaySales, todaySales) || other.todaySales == todaySales)&&(identical(other.todayTransactions, todayTransactions) || other.todayTransactions == todayTransactions)&&(identical(other.connectivity, connectivity) || other.connectivity == connectivity)&&(identical(other.health, health) || other.health == health)&&const DeepCollectionEquality().equals(other.healthReasons, healthReasons)&&(identical(other.batteryPercent, batteryPercent) || other.batteryPercent == batteryPercent)&&(identical(other.charging, charging) || other.charging == charging)&&(identical(other.connectionType, connectionType) || other.connectionType == connectionType)&&(identical(other.signal, signal) || other.signal == signal)&&(identical(other.printerStatus, printerStatus) || other.printerStatus == printerStatus)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.fees, fees) || other.fees == fees));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,tid,serialNumber,model,label,status,instantSettlement,activatedAt,lastHeartbeat,todaySales,todayTransactions,connectivity,health,const DeepCollectionEquality().hash(healthReasons),batteryPercent,charging,connectionType,signal,printerStatus,appVersion,fees]);

@override
String toString() {
  return 'TerminalResponse(id: $id, tid: $tid, serialNumber: $serialNumber, model: $model, label: $label, status: $status, instantSettlement: $instantSettlement, activatedAt: $activatedAt, lastHeartbeat: $lastHeartbeat, todaySales: $todaySales, todayTransactions: $todayTransactions, connectivity: $connectivity, health: $health, healthReasons: $healthReasons, batteryPercent: $batteryPercent, charging: $charging, connectionType: $connectionType, signal: $signal, printerStatus: $printerStatus, appVersion: $appVersion, fees: $fees)';
}


}

/// @nodoc
abstract mixin class $TerminalResponseCopyWith<$Res>  {
  factory $TerminalResponseCopyWith(TerminalResponse value, $Res Function(TerminalResponse) _then) = _$TerminalResponseCopyWithImpl;
@useResult
$Res call({
 String? id, String? tid, String? serialNumber, String? model, String? label, String? status,@LenientBool() bool? instantSettlement, String? activatedAt, String? lastHeartbeat,@LenientNum() num? todaySales,@LenientInt() int? todayTransactions, String? connectivity, String? health, List<String> healthReasons,@LenientInt() int? batteryPercent,@LenientBool() bool? charging, String? connectionType,@LenientInt() int? signal, String? printerStatus, String? appVersion, TerminalFees? fees
});


$TerminalFeesCopyWith<$Res>? get fees;

}
/// @nodoc
class _$TerminalResponseCopyWithImpl<$Res>
    implements $TerminalResponseCopyWith<$Res> {
  _$TerminalResponseCopyWithImpl(this._self, this._then);

  final TerminalResponse _self;
  final $Res Function(TerminalResponse) _then;

/// Create a copy of TerminalResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? tid = freezed,Object? serialNumber = freezed,Object? model = freezed,Object? label = freezed,Object? status = freezed,Object? instantSettlement = freezed,Object? activatedAt = freezed,Object? lastHeartbeat = freezed,Object? todaySales = freezed,Object? todayTransactions = freezed,Object? connectivity = freezed,Object? health = freezed,Object? healthReasons = null,Object? batteryPercent = freezed,Object? charging = freezed,Object? connectionType = freezed,Object? signal = freezed,Object? printerStatus = freezed,Object? appVersion = freezed,Object? fees = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,tid: freezed == tid ? _self.tid : tid // ignore: cast_nullable_to_non_nullable
as String?,serialNumber: freezed == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as String?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,instantSettlement: freezed == instantSettlement ? _self.instantSettlement : instantSettlement // ignore: cast_nullable_to_non_nullable
as bool?,activatedAt: freezed == activatedAt ? _self.activatedAt : activatedAt // ignore: cast_nullable_to_non_nullable
as String?,lastHeartbeat: freezed == lastHeartbeat ? _self.lastHeartbeat : lastHeartbeat // ignore: cast_nullable_to_non_nullable
as String?,todaySales: freezed == todaySales ? _self.todaySales : todaySales // ignore: cast_nullable_to_non_nullable
as num?,todayTransactions: freezed == todayTransactions ? _self.todayTransactions : todayTransactions // ignore: cast_nullable_to_non_nullable
as int?,connectivity: freezed == connectivity ? _self.connectivity : connectivity // ignore: cast_nullable_to_non_nullable
as String?,health: freezed == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as String?,healthReasons: null == healthReasons ? _self.healthReasons : healthReasons // ignore: cast_nullable_to_non_nullable
as List<String>,batteryPercent: freezed == batteryPercent ? _self.batteryPercent : batteryPercent // ignore: cast_nullable_to_non_nullable
as int?,charging: freezed == charging ? _self.charging : charging // ignore: cast_nullable_to_non_nullable
as bool?,connectionType: freezed == connectionType ? _self.connectionType : connectionType // ignore: cast_nullable_to_non_nullable
as String?,signal: freezed == signal ? _self.signal : signal // ignore: cast_nullable_to_non_nullable
as int?,printerStatus: freezed == printerStatus ? _self.printerStatus : printerStatus // ignore: cast_nullable_to_non_nullable
as String?,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,fees: freezed == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as TerminalFees?,
  ));
}
/// Create a copy of TerminalResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TerminalFeesCopyWith<$Res>? get fees {
    if (_self.fees == null) {
    return null;
  }

  return $TerminalFeesCopyWith<$Res>(_self.fees!, (value) {
    return _then(_self.copyWith(fees: value));
  });
}
}


/// Adds pattern-matching-related methods to [TerminalResponse].
extension TerminalResponsePatterns on TerminalResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TerminalResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TerminalResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TerminalResponse value)  $default,){
final _that = this;
switch (_that) {
case _TerminalResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TerminalResponse value)?  $default,){
final _that = this;
switch (_that) {
case _TerminalResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? tid,  String? serialNumber,  String? model,  String? label,  String? status, @LenientBool()  bool? instantSettlement,  String? activatedAt,  String? lastHeartbeat, @LenientNum()  num? todaySales, @LenientInt()  int? todayTransactions,  String? connectivity,  String? health,  List<String> healthReasons, @LenientInt()  int? batteryPercent, @LenientBool()  bool? charging,  String? connectionType, @LenientInt()  int? signal,  String? printerStatus,  String? appVersion,  TerminalFees? fees)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TerminalResponse() when $default != null:
return $default(_that.id,_that.tid,_that.serialNumber,_that.model,_that.label,_that.status,_that.instantSettlement,_that.activatedAt,_that.lastHeartbeat,_that.todaySales,_that.todayTransactions,_that.connectivity,_that.health,_that.healthReasons,_that.batteryPercent,_that.charging,_that.connectionType,_that.signal,_that.printerStatus,_that.appVersion,_that.fees);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? tid,  String? serialNumber,  String? model,  String? label,  String? status, @LenientBool()  bool? instantSettlement,  String? activatedAt,  String? lastHeartbeat, @LenientNum()  num? todaySales, @LenientInt()  int? todayTransactions,  String? connectivity,  String? health,  List<String> healthReasons, @LenientInt()  int? batteryPercent, @LenientBool()  bool? charging,  String? connectionType, @LenientInt()  int? signal,  String? printerStatus,  String? appVersion,  TerminalFees? fees)  $default,) {final _that = this;
switch (_that) {
case _TerminalResponse():
return $default(_that.id,_that.tid,_that.serialNumber,_that.model,_that.label,_that.status,_that.instantSettlement,_that.activatedAt,_that.lastHeartbeat,_that.todaySales,_that.todayTransactions,_that.connectivity,_that.health,_that.healthReasons,_that.batteryPercent,_that.charging,_that.connectionType,_that.signal,_that.printerStatus,_that.appVersion,_that.fees);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? tid,  String? serialNumber,  String? model,  String? label,  String? status, @LenientBool()  bool? instantSettlement,  String? activatedAt,  String? lastHeartbeat, @LenientNum()  num? todaySales, @LenientInt()  int? todayTransactions,  String? connectivity,  String? health,  List<String> healthReasons, @LenientInt()  int? batteryPercent, @LenientBool()  bool? charging,  String? connectionType, @LenientInt()  int? signal,  String? printerStatus,  String? appVersion,  TerminalFees? fees)?  $default,) {final _that = this;
switch (_that) {
case _TerminalResponse() when $default != null:
return $default(_that.id,_that.tid,_that.serialNumber,_that.model,_that.label,_that.status,_that.instantSettlement,_that.activatedAt,_that.lastHeartbeat,_that.todaySales,_that.todayTransactions,_that.connectivity,_that.health,_that.healthReasons,_that.batteryPercent,_that.charging,_that.connectionType,_that.signal,_that.printerStatus,_that.appVersion,_that.fees);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TerminalResponse implements TerminalResponse {
  const _TerminalResponse({this.id, this.tid, this.serialNumber, this.model, this.label, this.status, @LenientBool() this.instantSettlement, this.activatedAt, this.lastHeartbeat, @LenientNum() this.todaySales, @LenientInt() this.todayTransactions, this.connectivity, this.health, final  List<String> healthReasons = const <String>[], @LenientInt() this.batteryPercent, @LenientBool() this.charging, this.connectionType, @LenientInt() this.signal, this.printerStatus, this.appVersion, this.fees}): _healthReasons = healthReasons;
  factory _TerminalResponse.fromJson(Map<String, dynamic> json) => _$TerminalResponseFromJson(json);

@override final  String? id;
@override final  String? tid;
@override final  String? serialNumber;
@override final  String? model;
@override final  String? label;
@override final  String? status;
@override@LenientBool() final  bool? instantSettlement;
@override final  String? activatedAt;
@override final  String? lastHeartbeat;
@override@LenientNum() final  num? todaySales;
@override@LenientInt() final  int? todayTransactions;
// Terminal health (backend verdict + raw telemetry from heartbeats).
@override final  String? connectivity;
@override final  String? health;
 final  List<String> _healthReasons;
@override@JsonKey() List<String> get healthReasons {
  if (_healthReasons is EqualUnmodifiableListView) return _healthReasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_healthReasons);
}

@override@LenientInt() final  int? batteryPercent;
@override@LenientBool() final  bool? charging;
@override final  String? connectionType;
@override@LenientInt() final  int? signal;
@override final  String? printerStatus;
@override final  String? appVersion;
/// What Pokopay charges on this terminal; null on backends that don't
/// send it yet.
@override final  TerminalFees? fees;

/// Create a copy of TerminalResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TerminalResponseCopyWith<_TerminalResponse> get copyWith => __$TerminalResponseCopyWithImpl<_TerminalResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TerminalResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TerminalResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.tid, tid) || other.tid == tid)&&(identical(other.serialNumber, serialNumber) || other.serialNumber == serialNumber)&&(identical(other.model, model) || other.model == model)&&(identical(other.label, label) || other.label == label)&&(identical(other.status, status) || other.status == status)&&(identical(other.instantSettlement, instantSettlement) || other.instantSettlement == instantSettlement)&&(identical(other.activatedAt, activatedAt) || other.activatedAt == activatedAt)&&(identical(other.lastHeartbeat, lastHeartbeat) || other.lastHeartbeat == lastHeartbeat)&&(identical(other.todaySales, todaySales) || other.todaySales == todaySales)&&(identical(other.todayTransactions, todayTransactions) || other.todayTransactions == todayTransactions)&&(identical(other.connectivity, connectivity) || other.connectivity == connectivity)&&(identical(other.health, health) || other.health == health)&&const DeepCollectionEquality().equals(other._healthReasons, _healthReasons)&&(identical(other.batteryPercent, batteryPercent) || other.batteryPercent == batteryPercent)&&(identical(other.charging, charging) || other.charging == charging)&&(identical(other.connectionType, connectionType) || other.connectionType == connectionType)&&(identical(other.signal, signal) || other.signal == signal)&&(identical(other.printerStatus, printerStatus) || other.printerStatus == printerStatus)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.fees, fees) || other.fees == fees));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,tid,serialNumber,model,label,status,instantSettlement,activatedAt,lastHeartbeat,todaySales,todayTransactions,connectivity,health,const DeepCollectionEquality().hash(_healthReasons),batteryPercent,charging,connectionType,signal,printerStatus,appVersion,fees]);

@override
String toString() {
  return 'TerminalResponse(id: $id, tid: $tid, serialNumber: $serialNumber, model: $model, label: $label, status: $status, instantSettlement: $instantSettlement, activatedAt: $activatedAt, lastHeartbeat: $lastHeartbeat, todaySales: $todaySales, todayTransactions: $todayTransactions, connectivity: $connectivity, health: $health, healthReasons: $healthReasons, batteryPercent: $batteryPercent, charging: $charging, connectionType: $connectionType, signal: $signal, printerStatus: $printerStatus, appVersion: $appVersion, fees: $fees)';
}


}

/// @nodoc
abstract mixin class _$TerminalResponseCopyWith<$Res> implements $TerminalResponseCopyWith<$Res> {
  factory _$TerminalResponseCopyWith(_TerminalResponse value, $Res Function(_TerminalResponse) _then) = __$TerminalResponseCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? tid, String? serialNumber, String? model, String? label, String? status,@LenientBool() bool? instantSettlement, String? activatedAt, String? lastHeartbeat,@LenientNum() num? todaySales,@LenientInt() int? todayTransactions, String? connectivity, String? health, List<String> healthReasons,@LenientInt() int? batteryPercent,@LenientBool() bool? charging, String? connectionType,@LenientInt() int? signal, String? printerStatus, String? appVersion, TerminalFees? fees
});


@override $TerminalFeesCopyWith<$Res>? get fees;

}
/// @nodoc
class __$TerminalResponseCopyWithImpl<$Res>
    implements _$TerminalResponseCopyWith<$Res> {
  __$TerminalResponseCopyWithImpl(this._self, this._then);

  final _TerminalResponse _self;
  final $Res Function(_TerminalResponse) _then;

/// Create a copy of TerminalResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? tid = freezed,Object? serialNumber = freezed,Object? model = freezed,Object? label = freezed,Object? status = freezed,Object? instantSettlement = freezed,Object? activatedAt = freezed,Object? lastHeartbeat = freezed,Object? todaySales = freezed,Object? todayTransactions = freezed,Object? connectivity = freezed,Object? health = freezed,Object? healthReasons = null,Object? batteryPercent = freezed,Object? charging = freezed,Object? connectionType = freezed,Object? signal = freezed,Object? printerStatus = freezed,Object? appVersion = freezed,Object? fees = freezed,}) {
  return _then(_TerminalResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,tid: freezed == tid ? _self.tid : tid // ignore: cast_nullable_to_non_nullable
as String?,serialNumber: freezed == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as String?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,instantSettlement: freezed == instantSettlement ? _self.instantSettlement : instantSettlement // ignore: cast_nullable_to_non_nullable
as bool?,activatedAt: freezed == activatedAt ? _self.activatedAt : activatedAt // ignore: cast_nullable_to_non_nullable
as String?,lastHeartbeat: freezed == lastHeartbeat ? _self.lastHeartbeat : lastHeartbeat // ignore: cast_nullable_to_non_nullable
as String?,todaySales: freezed == todaySales ? _self.todaySales : todaySales // ignore: cast_nullable_to_non_nullable
as num?,todayTransactions: freezed == todayTransactions ? _self.todayTransactions : todayTransactions // ignore: cast_nullable_to_non_nullable
as int?,connectivity: freezed == connectivity ? _self.connectivity : connectivity // ignore: cast_nullable_to_non_nullable
as String?,health: freezed == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as String?,healthReasons: null == healthReasons ? _self._healthReasons : healthReasons // ignore: cast_nullable_to_non_nullable
as List<String>,batteryPercent: freezed == batteryPercent ? _self.batteryPercent : batteryPercent // ignore: cast_nullable_to_non_nullable
as int?,charging: freezed == charging ? _self.charging : charging // ignore: cast_nullable_to_non_nullable
as bool?,connectionType: freezed == connectionType ? _self.connectionType : connectionType // ignore: cast_nullable_to_non_nullable
as String?,signal: freezed == signal ? _self.signal : signal // ignore: cast_nullable_to_non_nullable
as int?,printerStatus: freezed == printerStatus ? _self.printerStatus : printerStatus // ignore: cast_nullable_to_non_nullable
as String?,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,fees: freezed == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as TerminalFees?,
  ));
}

/// Create a copy of TerminalResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TerminalFeesCopyWith<$Res>? get fees {
    if (_self.fees == null) {
    return null;
  }

  return $TerminalFeesCopyWith<$Res>(_self.fees!, (value) {
    return _then(_self.copyWith(fees: value));
  });
}
}


/// @nodoc
mixin _$TerminalFees {

/// PERCENTAGE, FLAT, TIERED or NONE.
 String? get feeType;@LenientNum() num? get percentage;@LenientNum() num? get capAmount;@LenientNum() num? get flatFee; List<FeeTierInfo> get tiers;
/// Create a copy of TerminalFees
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TerminalFeesCopyWith<TerminalFees> get copyWith => _$TerminalFeesCopyWithImpl<TerminalFees>(this as TerminalFees, _$identity);

  /// Serializes this TerminalFees to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TerminalFees&&(identical(other.feeType, feeType) || other.feeType == feeType)&&(identical(other.percentage, percentage) || other.percentage == percentage)&&(identical(other.capAmount, capAmount) || other.capAmount == capAmount)&&(identical(other.flatFee, flatFee) || other.flatFee == flatFee)&&const DeepCollectionEquality().equals(other.tiers, tiers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,feeType,percentage,capAmount,flatFee,const DeepCollectionEquality().hash(tiers));

@override
String toString() {
  return 'TerminalFees(feeType: $feeType, percentage: $percentage, capAmount: $capAmount, flatFee: $flatFee, tiers: $tiers)';
}


}

/// @nodoc
abstract mixin class $TerminalFeesCopyWith<$Res>  {
  factory $TerminalFeesCopyWith(TerminalFees value, $Res Function(TerminalFees) _then) = _$TerminalFeesCopyWithImpl;
@useResult
$Res call({
 String? feeType,@LenientNum() num? percentage,@LenientNum() num? capAmount,@LenientNum() num? flatFee, List<FeeTierInfo> tiers
});




}
/// @nodoc
class _$TerminalFeesCopyWithImpl<$Res>
    implements $TerminalFeesCopyWith<$Res> {
  _$TerminalFeesCopyWithImpl(this._self, this._then);

  final TerminalFees _self;
  final $Res Function(TerminalFees) _then;

/// Create a copy of TerminalFees
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? feeType = freezed,Object? percentage = freezed,Object? capAmount = freezed,Object? flatFee = freezed,Object? tiers = null,}) {
  return _then(_self.copyWith(
feeType: freezed == feeType ? _self.feeType : feeType // ignore: cast_nullable_to_non_nullable
as String?,percentage: freezed == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as num?,capAmount: freezed == capAmount ? _self.capAmount : capAmount // ignore: cast_nullable_to_non_nullable
as num?,flatFee: freezed == flatFee ? _self.flatFee : flatFee // ignore: cast_nullable_to_non_nullable
as num?,tiers: null == tiers ? _self.tiers : tiers // ignore: cast_nullable_to_non_nullable
as List<FeeTierInfo>,
  ));
}

}


/// Adds pattern-matching-related methods to [TerminalFees].
extension TerminalFeesPatterns on TerminalFees {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TerminalFees value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TerminalFees() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TerminalFees value)  $default,){
final _that = this;
switch (_that) {
case _TerminalFees():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TerminalFees value)?  $default,){
final _that = this;
switch (_that) {
case _TerminalFees() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? feeType, @LenientNum()  num? percentage, @LenientNum()  num? capAmount, @LenientNum()  num? flatFee,  List<FeeTierInfo> tiers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TerminalFees() when $default != null:
return $default(_that.feeType,_that.percentage,_that.capAmount,_that.flatFee,_that.tiers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? feeType, @LenientNum()  num? percentage, @LenientNum()  num? capAmount, @LenientNum()  num? flatFee,  List<FeeTierInfo> tiers)  $default,) {final _that = this;
switch (_that) {
case _TerminalFees():
return $default(_that.feeType,_that.percentage,_that.capAmount,_that.flatFee,_that.tiers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? feeType, @LenientNum()  num? percentage, @LenientNum()  num? capAmount, @LenientNum()  num? flatFee,  List<FeeTierInfo> tiers)?  $default,) {final _that = this;
switch (_that) {
case _TerminalFees() when $default != null:
return $default(_that.feeType,_that.percentage,_that.capAmount,_that.flatFee,_that.tiers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TerminalFees implements TerminalFees {
  const _TerminalFees({this.feeType, @LenientNum() this.percentage, @LenientNum() this.capAmount, @LenientNum() this.flatFee, final  List<FeeTierInfo> tiers = const <FeeTierInfo>[]}): _tiers = tiers;
  factory _TerminalFees.fromJson(Map<String, dynamic> json) => _$TerminalFeesFromJson(json);

/// PERCENTAGE, FLAT, TIERED or NONE.
@override final  String? feeType;
@override@LenientNum() final  num? percentage;
@override@LenientNum() final  num? capAmount;
@override@LenientNum() final  num? flatFee;
 final  List<FeeTierInfo> _tiers;
@override@JsonKey() List<FeeTierInfo> get tiers {
  if (_tiers is EqualUnmodifiableListView) return _tiers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tiers);
}


/// Create a copy of TerminalFees
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TerminalFeesCopyWith<_TerminalFees> get copyWith => __$TerminalFeesCopyWithImpl<_TerminalFees>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TerminalFeesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TerminalFees&&(identical(other.feeType, feeType) || other.feeType == feeType)&&(identical(other.percentage, percentage) || other.percentage == percentage)&&(identical(other.capAmount, capAmount) || other.capAmount == capAmount)&&(identical(other.flatFee, flatFee) || other.flatFee == flatFee)&&const DeepCollectionEquality().equals(other._tiers, _tiers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,feeType,percentage,capAmount,flatFee,const DeepCollectionEquality().hash(_tiers));

@override
String toString() {
  return 'TerminalFees(feeType: $feeType, percentage: $percentage, capAmount: $capAmount, flatFee: $flatFee, tiers: $tiers)';
}


}

/// @nodoc
abstract mixin class _$TerminalFeesCopyWith<$Res> implements $TerminalFeesCopyWith<$Res> {
  factory _$TerminalFeesCopyWith(_TerminalFees value, $Res Function(_TerminalFees) _then) = __$TerminalFeesCopyWithImpl;
@override @useResult
$Res call({
 String? feeType,@LenientNum() num? percentage,@LenientNum() num? capAmount,@LenientNum() num? flatFee, List<FeeTierInfo> tiers
});




}
/// @nodoc
class __$TerminalFeesCopyWithImpl<$Res>
    implements _$TerminalFeesCopyWith<$Res> {
  __$TerminalFeesCopyWithImpl(this._self, this._then);

  final _TerminalFees _self;
  final $Res Function(_TerminalFees) _then;

/// Create a copy of TerminalFees
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? feeType = freezed,Object? percentage = freezed,Object? capAmount = freezed,Object? flatFee = freezed,Object? tiers = null,}) {
  return _then(_TerminalFees(
feeType: freezed == feeType ? _self.feeType : feeType // ignore: cast_nullable_to_non_nullable
as String?,percentage: freezed == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as num?,capAmount: freezed == capAmount ? _self.capAmount : capAmount // ignore: cast_nullable_to_non_nullable
as num?,flatFee: freezed == flatFee ? _self.flatFee : flatFee // ignore: cast_nullable_to_non_nullable
as num?,tiers: null == tiers ? _self._tiers : tiers // ignore: cast_nullable_to_non_nullable
as List<FeeTierInfo>,
  ));
}


}


/// @nodoc
mixin _$FeeTierInfo {

@LenientNum() num? get from;@LenientNum() num? get to;@LenientNum() num? get percentage;
/// Create a copy of FeeTierInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeeTierInfoCopyWith<FeeTierInfo> get copyWith => _$FeeTierInfoCopyWithImpl<FeeTierInfo>(this as FeeTierInfo, _$identity);

  /// Serializes this FeeTierInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeeTierInfo&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.percentage, percentage) || other.percentage == percentage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,from,to,percentage);

@override
String toString() {
  return 'FeeTierInfo(from: $from, to: $to, percentage: $percentage)';
}


}

/// @nodoc
abstract mixin class $FeeTierInfoCopyWith<$Res>  {
  factory $FeeTierInfoCopyWith(FeeTierInfo value, $Res Function(FeeTierInfo) _then) = _$FeeTierInfoCopyWithImpl;
@useResult
$Res call({
@LenientNum() num? from,@LenientNum() num? to,@LenientNum() num? percentage
});




}
/// @nodoc
class _$FeeTierInfoCopyWithImpl<$Res>
    implements $FeeTierInfoCopyWith<$Res> {
  _$FeeTierInfoCopyWithImpl(this._self, this._then);

  final FeeTierInfo _self;
  final $Res Function(FeeTierInfo) _then;

/// Create a copy of FeeTierInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = freezed,Object? to = freezed,Object? percentage = freezed,}) {
  return _then(_self.copyWith(
from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as num?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as num?,percentage: freezed == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [FeeTierInfo].
extension FeeTierInfoPatterns on FeeTierInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeeTierInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeeTierInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeeTierInfo value)  $default,){
final _that = this;
switch (_that) {
case _FeeTierInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeeTierInfo value)?  $default,){
final _that = this;
switch (_that) {
case _FeeTierInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@LenientNum()  num? from, @LenientNum()  num? to, @LenientNum()  num? percentage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeeTierInfo() when $default != null:
return $default(_that.from,_that.to,_that.percentage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@LenientNum()  num? from, @LenientNum()  num? to, @LenientNum()  num? percentage)  $default,) {final _that = this;
switch (_that) {
case _FeeTierInfo():
return $default(_that.from,_that.to,_that.percentage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@LenientNum()  num? from, @LenientNum()  num? to, @LenientNum()  num? percentage)?  $default,) {final _that = this;
switch (_that) {
case _FeeTierInfo() when $default != null:
return $default(_that.from,_that.to,_that.percentage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FeeTierInfo implements FeeTierInfo {
  const _FeeTierInfo({@LenientNum() this.from, @LenientNum() this.to, @LenientNum() this.percentage});
  factory _FeeTierInfo.fromJson(Map<String, dynamic> json) => _$FeeTierInfoFromJson(json);

@override@LenientNum() final  num? from;
@override@LenientNum() final  num? to;
@override@LenientNum() final  num? percentage;

/// Create a copy of FeeTierInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeeTierInfoCopyWith<_FeeTierInfo> get copyWith => __$FeeTierInfoCopyWithImpl<_FeeTierInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeeTierInfoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeeTierInfo&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.percentage, percentage) || other.percentage == percentage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,from,to,percentage);

@override
String toString() {
  return 'FeeTierInfo(from: $from, to: $to, percentage: $percentage)';
}


}

/// @nodoc
abstract mixin class _$FeeTierInfoCopyWith<$Res> implements $FeeTierInfoCopyWith<$Res> {
  factory _$FeeTierInfoCopyWith(_FeeTierInfo value, $Res Function(_FeeTierInfo) _then) = __$FeeTierInfoCopyWithImpl;
@override @useResult
$Res call({
@LenientNum() num? from,@LenientNum() num? to,@LenientNum() num? percentage
});




}
/// @nodoc
class __$FeeTierInfoCopyWithImpl<$Res>
    implements _$FeeTierInfoCopyWith<$Res> {
  __$FeeTierInfoCopyWithImpl(this._self, this._then);

  final _FeeTierInfo _self;
  final $Res Function(_FeeTierInfo) _then;

/// Create a copy of FeeTierInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = freezed,Object? to = freezed,Object? percentage = freezed,}) {
  return _then(_FeeTierInfo(
from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as num?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as num?,percentage: freezed == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}


/// @nodoc
mixin _$MerchantPreferences {

@LenientBool() bool? get dailySettlementReport;@LenientBool() bool? get monthlySettlementReport; List<String> get reportRecipients; String? get language;@LenientBool() bool? get pushEnabled;@LenientNum() num? get dailyTarget;@LenientNum() num? get monthlyTarget;
/// Create a copy of MerchantPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MerchantPreferencesCopyWith<MerchantPreferences> get copyWith => _$MerchantPreferencesCopyWithImpl<MerchantPreferences>(this as MerchantPreferences, _$identity);

  /// Serializes this MerchantPreferences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MerchantPreferences&&(identical(other.dailySettlementReport, dailySettlementReport) || other.dailySettlementReport == dailySettlementReport)&&(identical(other.monthlySettlementReport, monthlySettlementReport) || other.monthlySettlementReport == monthlySettlementReport)&&const DeepCollectionEquality().equals(other.reportRecipients, reportRecipients)&&(identical(other.language, language) || other.language == language)&&(identical(other.pushEnabled, pushEnabled) || other.pushEnabled == pushEnabled)&&(identical(other.dailyTarget, dailyTarget) || other.dailyTarget == dailyTarget)&&(identical(other.monthlyTarget, monthlyTarget) || other.monthlyTarget == monthlyTarget));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,dailySettlementReport,monthlySettlementReport,const DeepCollectionEquality().hash(reportRecipients),language,pushEnabled,dailyTarget,monthlyTarget);

@override
String toString() {
  return 'MerchantPreferences(dailySettlementReport: $dailySettlementReport, monthlySettlementReport: $monthlySettlementReport, reportRecipients: $reportRecipients, language: $language, pushEnabled: $pushEnabled, dailyTarget: $dailyTarget, monthlyTarget: $monthlyTarget)';
}


}

/// @nodoc
abstract mixin class $MerchantPreferencesCopyWith<$Res>  {
  factory $MerchantPreferencesCopyWith(MerchantPreferences value, $Res Function(MerchantPreferences) _then) = _$MerchantPreferencesCopyWithImpl;
@useResult
$Res call({
@LenientBool() bool? dailySettlementReport,@LenientBool() bool? monthlySettlementReport, List<String> reportRecipients, String? language,@LenientBool() bool? pushEnabled,@LenientNum() num? dailyTarget,@LenientNum() num? monthlyTarget
});




}
/// @nodoc
class _$MerchantPreferencesCopyWithImpl<$Res>
    implements $MerchantPreferencesCopyWith<$Res> {
  _$MerchantPreferencesCopyWithImpl(this._self, this._then);

  final MerchantPreferences _self;
  final $Res Function(MerchantPreferences) _then;

/// Create a copy of MerchantPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dailySettlementReport = freezed,Object? monthlySettlementReport = freezed,Object? reportRecipients = null,Object? language = freezed,Object? pushEnabled = freezed,Object? dailyTarget = freezed,Object? monthlyTarget = freezed,}) {
  return _then(_self.copyWith(
dailySettlementReport: freezed == dailySettlementReport ? _self.dailySettlementReport : dailySettlementReport // ignore: cast_nullable_to_non_nullable
as bool?,monthlySettlementReport: freezed == monthlySettlementReport ? _self.monthlySettlementReport : monthlySettlementReport // ignore: cast_nullable_to_non_nullable
as bool?,reportRecipients: null == reportRecipients ? _self.reportRecipients : reportRecipients // ignore: cast_nullable_to_non_nullable
as List<String>,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,pushEnabled: freezed == pushEnabled ? _self.pushEnabled : pushEnabled // ignore: cast_nullable_to_non_nullable
as bool?,dailyTarget: freezed == dailyTarget ? _self.dailyTarget : dailyTarget // ignore: cast_nullable_to_non_nullable
as num?,monthlyTarget: freezed == monthlyTarget ? _self.monthlyTarget : monthlyTarget // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [MerchantPreferences].
extension MerchantPreferencesPatterns on MerchantPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MerchantPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MerchantPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MerchantPreferences value)  $default,){
final _that = this;
switch (_that) {
case _MerchantPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MerchantPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _MerchantPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@LenientBool()  bool? dailySettlementReport, @LenientBool()  bool? monthlySettlementReport,  List<String> reportRecipients,  String? language, @LenientBool()  bool? pushEnabled, @LenientNum()  num? dailyTarget, @LenientNum()  num? monthlyTarget)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MerchantPreferences() when $default != null:
return $default(_that.dailySettlementReport,_that.monthlySettlementReport,_that.reportRecipients,_that.language,_that.pushEnabled,_that.dailyTarget,_that.monthlyTarget);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@LenientBool()  bool? dailySettlementReport, @LenientBool()  bool? monthlySettlementReport,  List<String> reportRecipients,  String? language, @LenientBool()  bool? pushEnabled, @LenientNum()  num? dailyTarget, @LenientNum()  num? monthlyTarget)  $default,) {final _that = this;
switch (_that) {
case _MerchantPreferences():
return $default(_that.dailySettlementReport,_that.monthlySettlementReport,_that.reportRecipients,_that.language,_that.pushEnabled,_that.dailyTarget,_that.monthlyTarget);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@LenientBool()  bool? dailySettlementReport, @LenientBool()  bool? monthlySettlementReport,  List<String> reportRecipients,  String? language, @LenientBool()  bool? pushEnabled, @LenientNum()  num? dailyTarget, @LenientNum()  num? monthlyTarget)?  $default,) {final _that = this;
switch (_that) {
case _MerchantPreferences() when $default != null:
return $default(_that.dailySettlementReport,_that.monthlySettlementReport,_that.reportRecipients,_that.language,_that.pushEnabled,_that.dailyTarget,_that.monthlyTarget);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MerchantPreferences implements MerchantPreferences {
  const _MerchantPreferences({@LenientBool() this.dailySettlementReport, @LenientBool() this.monthlySettlementReport, final  List<String> reportRecipients = const <String>[], this.language, @LenientBool() this.pushEnabled, @LenientNum() this.dailyTarget, @LenientNum() this.monthlyTarget}): _reportRecipients = reportRecipients;
  factory _MerchantPreferences.fromJson(Map<String, dynamic> json) => _$MerchantPreferencesFromJson(json);

@override@LenientBool() final  bool? dailySettlementReport;
@override@LenientBool() final  bool? monthlySettlementReport;
 final  List<String> _reportRecipients;
@override@JsonKey() List<String> get reportRecipients {
  if (_reportRecipients is EqualUnmodifiableListView) return _reportRecipients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reportRecipients);
}

@override final  String? language;
@override@LenientBool() final  bool? pushEnabled;
@override@LenientNum() final  num? dailyTarget;
@override@LenientNum() final  num? monthlyTarget;

/// Create a copy of MerchantPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MerchantPreferencesCopyWith<_MerchantPreferences> get copyWith => __$MerchantPreferencesCopyWithImpl<_MerchantPreferences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MerchantPreferencesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MerchantPreferences&&(identical(other.dailySettlementReport, dailySettlementReport) || other.dailySettlementReport == dailySettlementReport)&&(identical(other.monthlySettlementReport, monthlySettlementReport) || other.monthlySettlementReport == monthlySettlementReport)&&const DeepCollectionEquality().equals(other._reportRecipients, _reportRecipients)&&(identical(other.language, language) || other.language == language)&&(identical(other.pushEnabled, pushEnabled) || other.pushEnabled == pushEnabled)&&(identical(other.dailyTarget, dailyTarget) || other.dailyTarget == dailyTarget)&&(identical(other.monthlyTarget, monthlyTarget) || other.monthlyTarget == monthlyTarget));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,dailySettlementReport,monthlySettlementReport,const DeepCollectionEquality().hash(_reportRecipients),language,pushEnabled,dailyTarget,monthlyTarget);

@override
String toString() {
  return 'MerchantPreferences(dailySettlementReport: $dailySettlementReport, monthlySettlementReport: $monthlySettlementReport, reportRecipients: $reportRecipients, language: $language, pushEnabled: $pushEnabled, dailyTarget: $dailyTarget, monthlyTarget: $monthlyTarget)';
}


}

/// @nodoc
abstract mixin class _$MerchantPreferencesCopyWith<$Res> implements $MerchantPreferencesCopyWith<$Res> {
  factory _$MerchantPreferencesCopyWith(_MerchantPreferences value, $Res Function(_MerchantPreferences) _then) = __$MerchantPreferencesCopyWithImpl;
@override @useResult
$Res call({
@LenientBool() bool? dailySettlementReport,@LenientBool() bool? monthlySettlementReport, List<String> reportRecipients, String? language,@LenientBool() bool? pushEnabled,@LenientNum() num? dailyTarget,@LenientNum() num? monthlyTarget
});




}
/// @nodoc
class __$MerchantPreferencesCopyWithImpl<$Res>
    implements _$MerchantPreferencesCopyWith<$Res> {
  __$MerchantPreferencesCopyWithImpl(this._self, this._then);

  final _MerchantPreferences _self;
  final $Res Function(_MerchantPreferences) _then;

/// Create a copy of MerchantPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dailySettlementReport = freezed,Object? monthlySettlementReport = freezed,Object? reportRecipients = null,Object? language = freezed,Object? pushEnabled = freezed,Object? dailyTarget = freezed,Object? monthlyTarget = freezed,}) {
  return _then(_MerchantPreferences(
dailySettlementReport: freezed == dailySettlementReport ? _self.dailySettlementReport : dailySettlementReport // ignore: cast_nullable_to_non_nullable
as bool?,monthlySettlementReport: freezed == monthlySettlementReport ? _self.monthlySettlementReport : monthlySettlementReport // ignore: cast_nullable_to_non_nullable
as bool?,reportRecipients: null == reportRecipients ? _self._reportRecipients : reportRecipients // ignore: cast_nullable_to_non_nullable
as List<String>,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,pushEnabled: freezed == pushEnabled ? _self.pushEnabled : pushEnabled // ignore: cast_nullable_to_non_nullable
as bool?,dailyTarget: freezed == dailyTarget ? _self.dailyTarget : dailyTarget // ignore: cast_nullable_to_non_nullable
as num?,monthlyTarget: freezed == monthlyTarget ? _self.monthlyTarget : monthlyTarget // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}


/// @nodoc
mixin _$StatementResponse {

 String? get id; String? get period;@LenientNum() num? get grossSales;@LenientNum() num? get fees;@LenientNum() num? get netSettled;@LenientInt() int? get settlementCount; String? get generatedAt;
/// Create a copy of StatementResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatementResponseCopyWith<StatementResponse> get copyWith => _$StatementResponseCopyWithImpl<StatementResponse>(this as StatementResponse, _$identity);

  /// Serializes this StatementResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatementResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.period, period) || other.period == period)&&(identical(other.grossSales, grossSales) || other.grossSales == grossSales)&&(identical(other.fees, fees) || other.fees == fees)&&(identical(other.netSettled, netSettled) || other.netSettled == netSettled)&&(identical(other.settlementCount, settlementCount) || other.settlementCount == settlementCount)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,period,grossSales,fees,netSettled,settlementCount,generatedAt);

@override
String toString() {
  return 'StatementResponse(id: $id, period: $period, grossSales: $grossSales, fees: $fees, netSettled: $netSettled, settlementCount: $settlementCount, generatedAt: $generatedAt)';
}


}

/// @nodoc
abstract mixin class $StatementResponseCopyWith<$Res>  {
  factory $StatementResponseCopyWith(StatementResponse value, $Res Function(StatementResponse) _then) = _$StatementResponseCopyWithImpl;
@useResult
$Res call({
 String? id, String? period,@LenientNum() num? grossSales,@LenientNum() num? fees,@LenientNum() num? netSettled,@LenientInt() int? settlementCount, String? generatedAt
});




}
/// @nodoc
class _$StatementResponseCopyWithImpl<$Res>
    implements $StatementResponseCopyWith<$Res> {
  _$StatementResponseCopyWithImpl(this._self, this._then);

  final StatementResponse _self;
  final $Res Function(StatementResponse) _then;

/// Create a copy of StatementResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? period = freezed,Object? grossSales = freezed,Object? fees = freezed,Object? netSettled = freezed,Object? settlementCount = freezed,Object? generatedAt = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,period: freezed == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as String?,grossSales: freezed == grossSales ? _self.grossSales : grossSales // ignore: cast_nullable_to_non_nullable
as num?,fees: freezed == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as num?,netSettled: freezed == netSettled ? _self.netSettled : netSettled // ignore: cast_nullable_to_non_nullable
as num?,settlementCount: freezed == settlementCount ? _self.settlementCount : settlementCount // ignore: cast_nullable_to_non_nullable
as int?,generatedAt: freezed == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StatementResponse].
extension StatementResponsePatterns on StatementResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StatementResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StatementResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StatementResponse value)  $default,){
final _that = this;
switch (_that) {
case _StatementResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StatementResponse value)?  $default,){
final _that = this;
switch (_that) {
case _StatementResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? period, @LenientNum()  num? grossSales, @LenientNum()  num? fees, @LenientNum()  num? netSettled, @LenientInt()  int? settlementCount,  String? generatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StatementResponse() when $default != null:
return $default(_that.id,_that.period,_that.grossSales,_that.fees,_that.netSettled,_that.settlementCount,_that.generatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? period, @LenientNum()  num? grossSales, @LenientNum()  num? fees, @LenientNum()  num? netSettled, @LenientInt()  int? settlementCount,  String? generatedAt)  $default,) {final _that = this;
switch (_that) {
case _StatementResponse():
return $default(_that.id,_that.period,_that.grossSales,_that.fees,_that.netSettled,_that.settlementCount,_that.generatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? period, @LenientNum()  num? grossSales, @LenientNum()  num? fees, @LenientNum()  num? netSettled, @LenientInt()  int? settlementCount,  String? generatedAt)?  $default,) {final _that = this;
switch (_that) {
case _StatementResponse() when $default != null:
return $default(_that.id,_that.period,_that.grossSales,_that.fees,_that.netSettled,_that.settlementCount,_that.generatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StatementResponse implements StatementResponse {
  const _StatementResponse({this.id, this.period, @LenientNum() this.grossSales, @LenientNum() this.fees, @LenientNum() this.netSettled, @LenientInt() this.settlementCount, this.generatedAt});
  factory _StatementResponse.fromJson(Map<String, dynamic> json) => _$StatementResponseFromJson(json);

@override final  String? id;
@override final  String? period;
@override@LenientNum() final  num? grossSales;
@override@LenientNum() final  num? fees;
@override@LenientNum() final  num? netSettled;
@override@LenientInt() final  int? settlementCount;
@override final  String? generatedAt;

/// Create a copy of StatementResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StatementResponseCopyWith<_StatementResponse> get copyWith => __$StatementResponseCopyWithImpl<_StatementResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StatementResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StatementResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.period, period) || other.period == period)&&(identical(other.grossSales, grossSales) || other.grossSales == grossSales)&&(identical(other.fees, fees) || other.fees == fees)&&(identical(other.netSettled, netSettled) || other.netSettled == netSettled)&&(identical(other.settlementCount, settlementCount) || other.settlementCount == settlementCount)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,period,grossSales,fees,netSettled,settlementCount,generatedAt);

@override
String toString() {
  return 'StatementResponse(id: $id, period: $period, grossSales: $grossSales, fees: $fees, netSettled: $netSettled, settlementCount: $settlementCount, generatedAt: $generatedAt)';
}


}

/// @nodoc
abstract mixin class _$StatementResponseCopyWith<$Res> implements $StatementResponseCopyWith<$Res> {
  factory _$StatementResponseCopyWith(_StatementResponse value, $Res Function(_StatementResponse) _then) = __$StatementResponseCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? period,@LenientNum() num? grossSales,@LenientNum() num? fees,@LenientNum() num? netSettled,@LenientInt() int? settlementCount, String? generatedAt
});




}
/// @nodoc
class __$StatementResponseCopyWithImpl<$Res>
    implements _$StatementResponseCopyWith<$Res> {
  __$StatementResponseCopyWithImpl(this._self, this._then);

  final _StatementResponse _self;
  final $Res Function(_StatementResponse) _then;

/// Create a copy of StatementResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? period = freezed,Object? grossSales = freezed,Object? fees = freezed,Object? netSettled = freezed,Object? settlementCount = freezed,Object? generatedAt = freezed,}) {
  return _then(_StatementResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,period: freezed == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as String?,grossSales: freezed == grossSales ? _self.grossSales : grossSales // ignore: cast_nullable_to_non_nullable
as num?,fees: freezed == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as num?,netSettled: freezed == netSettled ? _self.netSettled : netSettled // ignore: cast_nullable_to_non_nullable
as num?,settlementCount: freezed == settlementCount ? _self.settlementCount : settlementCount // ignore: cast_nullable_to_non_nullable
as int?,generatedAt: freezed == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$NotificationItem {

 String? get id; String? get type; String? get title; String? get body; String? get reference;@LenientFlag() bool get read; String? get createdAt;// Suspicious-activity alerts (type == SUSPICIOUS_ACTIVITY) only.
 String? get severity; String? get rule;@LenientMap() Map<String, dynamic>? get evidence;@LenientFlag() bool get acknowledged;
/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationItemCopyWith<NotificationItem> get copyWith => _$NotificationItemCopyWithImpl<NotificationItem>(this as NotificationItem, _$identity);

  /// Serializes this NotificationItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationItem&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.read, read) || other.read == read)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.rule, rule) || other.rule == rule)&&const DeepCollectionEquality().equals(other.evidence, evidence)&&(identical(other.acknowledged, acknowledged) || other.acknowledged == acknowledged));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,title,body,reference,read,createdAt,severity,rule,const DeepCollectionEquality().hash(evidence),acknowledged);

@override
String toString() {
  return 'NotificationItem(id: $id, type: $type, title: $title, body: $body, reference: $reference, read: $read, createdAt: $createdAt, severity: $severity, rule: $rule, evidence: $evidence, acknowledged: $acknowledged)';
}


}

/// @nodoc
abstract mixin class $NotificationItemCopyWith<$Res>  {
  factory $NotificationItemCopyWith(NotificationItem value, $Res Function(NotificationItem) _then) = _$NotificationItemCopyWithImpl;
@useResult
$Res call({
 String? id, String? type, String? title, String? body, String? reference,@LenientFlag() bool read, String? createdAt, String? severity, String? rule,@LenientMap() Map<String, dynamic>? evidence,@LenientFlag() bool acknowledged
});




}
/// @nodoc
class _$NotificationItemCopyWithImpl<$Res>
    implements $NotificationItemCopyWith<$Res> {
  _$NotificationItemCopyWithImpl(this._self, this._then);

  final NotificationItem _self;
  final $Res Function(NotificationItem) _then;

/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? type = freezed,Object? title = freezed,Object? body = freezed,Object? reference = freezed,Object? read = null,Object? createdAt = freezed,Object? severity = freezed,Object? rule = freezed,Object? evidence = freezed,Object? acknowledged = null,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,severity: freezed == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String?,rule: freezed == rule ? _self.rule : rule // ignore: cast_nullable_to_non_nullable
as String?,evidence: freezed == evidence ? _self.evidence : evidence // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,acknowledged: null == acknowledged ? _self.acknowledged : acknowledged // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationItem].
extension NotificationItemPatterns on NotificationItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationItem value)  $default,){
final _that = this;
switch (_that) {
case _NotificationItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationItem value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? type,  String? title,  String? body,  String? reference, @LenientFlag()  bool read,  String? createdAt,  String? severity,  String? rule, @LenientMap()  Map<String, dynamic>? evidence, @LenientFlag()  bool acknowledged)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
return $default(_that.id,_that.type,_that.title,_that.body,_that.reference,_that.read,_that.createdAt,_that.severity,_that.rule,_that.evidence,_that.acknowledged);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? type,  String? title,  String? body,  String? reference, @LenientFlag()  bool read,  String? createdAt,  String? severity,  String? rule, @LenientMap()  Map<String, dynamic>? evidence, @LenientFlag()  bool acknowledged)  $default,) {final _that = this;
switch (_that) {
case _NotificationItem():
return $default(_that.id,_that.type,_that.title,_that.body,_that.reference,_that.read,_that.createdAt,_that.severity,_that.rule,_that.evidence,_that.acknowledged);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? type,  String? title,  String? body,  String? reference, @LenientFlag()  bool read,  String? createdAt,  String? severity,  String? rule, @LenientMap()  Map<String, dynamic>? evidence, @LenientFlag()  bool acknowledged)?  $default,) {final _that = this;
switch (_that) {
case _NotificationItem() when $default != null:
return $default(_that.id,_that.type,_that.title,_that.body,_that.reference,_that.read,_that.createdAt,_that.severity,_that.rule,_that.evidence,_that.acknowledged);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationItem extends NotificationItem {
  const _NotificationItem({this.id, this.type, this.title, this.body, this.reference, @LenientFlag() this.read = false, this.createdAt, this.severity, this.rule, @LenientMap() final  Map<String, dynamic>? evidence, @LenientFlag() this.acknowledged = false}): _evidence = evidence,super._();
  factory _NotificationItem.fromJson(Map<String, dynamic> json) => _$NotificationItemFromJson(json);

@override final  String? id;
@override final  String? type;
@override final  String? title;
@override final  String? body;
@override final  String? reference;
@override@JsonKey()@LenientFlag() final  bool read;
@override final  String? createdAt;
// Suspicious-activity alerts (type == SUSPICIOUS_ACTIVITY) only.
@override final  String? severity;
@override final  String? rule;
 final  Map<String, dynamic>? _evidence;
@override@LenientMap() Map<String, dynamic>? get evidence {
  final value = _evidence;
  if (value == null) return null;
  if (_evidence is EqualUnmodifiableMapView) return _evidence;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey()@LenientFlag() final  bool acknowledged;

/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationItemCopyWith<_NotificationItem> get copyWith => __$NotificationItemCopyWithImpl<_NotificationItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationItem&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.body, body) || other.body == body)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.read, read) || other.read == read)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.rule, rule) || other.rule == rule)&&const DeepCollectionEquality().equals(other._evidence, _evidence)&&(identical(other.acknowledged, acknowledged) || other.acknowledged == acknowledged));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,title,body,reference,read,createdAt,severity,rule,const DeepCollectionEquality().hash(_evidence),acknowledged);

@override
String toString() {
  return 'NotificationItem(id: $id, type: $type, title: $title, body: $body, reference: $reference, read: $read, createdAt: $createdAt, severity: $severity, rule: $rule, evidence: $evidence, acknowledged: $acknowledged)';
}


}

/// @nodoc
abstract mixin class _$NotificationItemCopyWith<$Res> implements $NotificationItemCopyWith<$Res> {
  factory _$NotificationItemCopyWith(_NotificationItem value, $Res Function(_NotificationItem) _then) = __$NotificationItemCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? type, String? title, String? body, String? reference,@LenientFlag() bool read, String? createdAt, String? severity, String? rule,@LenientMap() Map<String, dynamic>? evidence,@LenientFlag() bool acknowledged
});




}
/// @nodoc
class __$NotificationItemCopyWithImpl<$Res>
    implements _$NotificationItemCopyWith<$Res> {
  __$NotificationItemCopyWithImpl(this._self, this._then);

  final _NotificationItem _self;
  final $Res Function(_NotificationItem) _then;

/// Create a copy of NotificationItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? type = freezed,Object? title = freezed,Object? body = freezed,Object? reference = freezed,Object? read = null,Object? createdAt = freezed,Object? severity = freezed,Object? rule = freezed,Object? evidence = freezed,Object? acknowledged = null,}) {
  return _then(_NotificationItem(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,severity: freezed == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String?,rule: freezed == rule ? _self.rule : rule // ignore: cast_nullable_to_non_nullable
as String?,evidence: freezed == evidence ? _self._evidence : evidence // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,acknowledged: null == acknowledged ? _self.acknowledged : acknowledged // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$NotificationFeed {

 int get unreadCount; List<NotificationItem> get content;@LenientInt() int? get totalElements;@LenientInt() int? get number;@LenientInt() int? get size;@LenientBool() bool? get last;
/// Create a copy of NotificationFeed
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationFeedCopyWith<NotificationFeed> get copyWith => _$NotificationFeedCopyWithImpl<NotificationFeed>(this as NotificationFeed, _$identity);

  /// Serializes this NotificationFeed to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationFeed&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&const DeepCollectionEquality().equals(other.content, content)&&(identical(other.totalElements, totalElements) || other.totalElements == totalElements)&&(identical(other.number, number) || other.number == number)&&(identical(other.size, size) || other.size == size)&&(identical(other.last, last) || other.last == last));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unreadCount,const DeepCollectionEquality().hash(content),totalElements,number,size,last);

@override
String toString() {
  return 'NotificationFeed(unreadCount: $unreadCount, content: $content, totalElements: $totalElements, number: $number, size: $size, last: $last)';
}


}

/// @nodoc
abstract mixin class $NotificationFeedCopyWith<$Res>  {
  factory $NotificationFeedCopyWith(NotificationFeed value, $Res Function(NotificationFeed) _then) = _$NotificationFeedCopyWithImpl;
@useResult
$Res call({
 int unreadCount, List<NotificationItem> content,@LenientInt() int? totalElements,@LenientInt() int? number,@LenientInt() int? size,@LenientBool() bool? last
});




}
/// @nodoc
class _$NotificationFeedCopyWithImpl<$Res>
    implements $NotificationFeedCopyWith<$Res> {
  _$NotificationFeedCopyWithImpl(this._self, this._then);

  final NotificationFeed _self;
  final $Res Function(NotificationFeed) _then;

/// Create a copy of NotificationFeed
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unreadCount = null,Object? content = null,Object? totalElements = freezed,Object? number = freezed,Object? size = freezed,Object? last = freezed,}) {
  return _then(_self.copyWith(
unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as List<NotificationItem>,totalElements: freezed == totalElements ? _self.totalElements : totalElements // ignore: cast_nullable_to_non_nullable
as int?,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int?,last: freezed == last ? _self.last : last // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationFeed].
extension NotificationFeedPatterns on NotificationFeed {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationFeed value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationFeed() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationFeed value)  $default,){
final _that = this;
switch (_that) {
case _NotificationFeed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationFeed value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationFeed() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int unreadCount,  List<NotificationItem> content, @LenientInt()  int? totalElements, @LenientInt()  int? number, @LenientInt()  int? size, @LenientBool()  bool? last)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationFeed() when $default != null:
return $default(_that.unreadCount,_that.content,_that.totalElements,_that.number,_that.size,_that.last);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int unreadCount,  List<NotificationItem> content, @LenientInt()  int? totalElements, @LenientInt()  int? number, @LenientInt()  int? size, @LenientBool()  bool? last)  $default,) {final _that = this;
switch (_that) {
case _NotificationFeed():
return $default(_that.unreadCount,_that.content,_that.totalElements,_that.number,_that.size,_that.last);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int unreadCount,  List<NotificationItem> content, @LenientInt()  int? totalElements, @LenientInt()  int? number, @LenientInt()  int? size, @LenientBool()  bool? last)?  $default,) {final _that = this;
switch (_that) {
case _NotificationFeed() when $default != null:
return $default(_that.unreadCount,_that.content,_that.totalElements,_that.number,_that.size,_that.last);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationFeed implements NotificationFeed {
  const _NotificationFeed({this.unreadCount = 0, final  List<NotificationItem> content = const <NotificationItem>[], @LenientInt() this.totalElements, @LenientInt() this.number, @LenientInt() this.size, @LenientBool() this.last}): _content = content;
  factory _NotificationFeed.fromJson(Map<String, dynamic> json) => _$NotificationFeedFromJson(json);

@override@JsonKey() final  int unreadCount;
 final  List<NotificationItem> _content;
@override@JsonKey() List<NotificationItem> get content {
  if (_content is EqualUnmodifiableListView) return _content;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_content);
}

@override@LenientInt() final  int? totalElements;
@override@LenientInt() final  int? number;
@override@LenientInt() final  int? size;
@override@LenientBool() final  bool? last;

/// Create a copy of NotificationFeed
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationFeedCopyWith<_NotificationFeed> get copyWith => __$NotificationFeedCopyWithImpl<_NotificationFeed>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationFeedToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationFeed&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&const DeepCollectionEquality().equals(other._content, _content)&&(identical(other.totalElements, totalElements) || other.totalElements == totalElements)&&(identical(other.number, number) || other.number == number)&&(identical(other.size, size) || other.size == size)&&(identical(other.last, last) || other.last == last));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,unreadCount,const DeepCollectionEquality().hash(_content),totalElements,number,size,last);

@override
String toString() {
  return 'NotificationFeed(unreadCount: $unreadCount, content: $content, totalElements: $totalElements, number: $number, size: $size, last: $last)';
}


}

/// @nodoc
abstract mixin class _$NotificationFeedCopyWith<$Res> implements $NotificationFeedCopyWith<$Res> {
  factory _$NotificationFeedCopyWith(_NotificationFeed value, $Res Function(_NotificationFeed) _then) = __$NotificationFeedCopyWithImpl;
@override @useResult
$Res call({
 int unreadCount, List<NotificationItem> content,@LenientInt() int? totalElements,@LenientInt() int? number,@LenientInt() int? size,@LenientBool() bool? last
});




}
/// @nodoc
class __$NotificationFeedCopyWithImpl<$Res>
    implements _$NotificationFeedCopyWith<$Res> {
  __$NotificationFeedCopyWithImpl(this._self, this._then);

  final _NotificationFeed _self;
  final $Res Function(_NotificationFeed) _then;

/// Create a copy of NotificationFeed
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unreadCount = null,Object? content = null,Object? totalElements = freezed,Object? number = freezed,Object? size = freezed,Object? last = freezed,}) {
  return _then(_NotificationFeed(
unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,content: null == content ? _self._content : content // ignore: cast_nullable_to_non_nullable
as List<NotificationItem>,totalElements: freezed == totalElements ? _self.totalElements : totalElements // ignore: cast_nullable_to_non_nullable
as int?,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int?,last: freezed == last ? _self.last : last // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
