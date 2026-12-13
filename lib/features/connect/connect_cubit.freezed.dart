// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'connect_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConnectState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConnectState()';
}


}

/// @nodoc
class $ConnectStateCopyWith<$Res>  {
$ConnectStateCopyWith(ConnectState _, $Res Function(ConnectState) __);
}


/// Adds pattern-matching-related methods to [ConnectState].
extension ConnectStatePatterns on ConnectState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ConnectIdle value)?  idle,TResult Function( ConnectJoining value)?  joining,TResult Function( ConnectWorking value)?  working,TResult Function( ConnectExchanging value)?  exchanging,TResult Function( ConnectConnected value)?  connected,TResult Function( ConnectLost value)?  lost,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ConnectIdle() when idle != null:
return idle(_that);case ConnectJoining() when joining != null:
return joining(_that);case ConnectWorking() when working != null:
return working(_that);case ConnectExchanging() when exchanging != null:
return exchanging(_that);case ConnectConnected() when connected != null:
return connected(_that);case ConnectLost() when lost != null:
return lost(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ConnectIdle value)  idle,required TResult Function( ConnectJoining value)  joining,required TResult Function( ConnectWorking value)  working,required TResult Function( ConnectExchanging value)  exchanging,required TResult Function( ConnectConnected value)  connected,required TResult Function( ConnectLost value)  lost,}){
final _that = this;
switch (_that) {
case ConnectIdle():
return idle(_that);case ConnectJoining():
return joining(_that);case ConnectWorking():
return working(_that);case ConnectExchanging():
return exchanging(_that);case ConnectConnected():
return connected(_that);case ConnectLost():
return lost(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ConnectIdle value)?  idle,TResult? Function( ConnectJoining value)?  joining,TResult? Function( ConnectWorking value)?  working,TResult? Function( ConnectExchanging value)?  exchanging,TResult? Function( ConnectConnected value)?  connected,TResult? Function( ConnectLost value)?  lost,}){
final _that = this;
switch (_that) {
case ConnectIdle() when idle != null:
return idle(_that);case ConnectJoining() when joining != null:
return joining(_that);case ConnectWorking() when working != null:
return working(_that);case ConnectExchanging() when exchanging != null:
return exchanging(_that);case ConnectConnected() when connected != null:
return connected(_that);case ConnectLost() when lost != null:
return lost(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? error)?  idle,TResult Function( String? error)?  joining,TResult Function()?  working,TResult Function( String code,  bool needsReply,  String? confirmation,  String? error)?  exchanging,TResult Function( String confirmation,  List<String> log)?  connected,TResult Function()?  lost,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ConnectIdle() when idle != null:
return idle(_that.error);case ConnectJoining() when joining != null:
return joining(_that.error);case ConnectWorking() when working != null:
return working();case ConnectExchanging() when exchanging != null:
return exchanging(_that.code,_that.needsReply,_that.confirmation,_that.error);case ConnectConnected() when connected != null:
return connected(_that.confirmation,_that.log);case ConnectLost() when lost != null:
return lost();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? error)  idle,required TResult Function( String? error)  joining,required TResult Function()  working,required TResult Function( String code,  bool needsReply,  String? confirmation,  String? error)  exchanging,required TResult Function( String confirmation,  List<String> log)  connected,required TResult Function()  lost,}) {final _that = this;
switch (_that) {
case ConnectIdle():
return idle(_that.error);case ConnectJoining():
return joining(_that.error);case ConnectWorking():
return working();case ConnectExchanging():
return exchanging(_that.code,_that.needsReply,_that.confirmation,_that.error);case ConnectConnected():
return connected(_that.confirmation,_that.log);case ConnectLost():
return lost();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? error)?  idle,TResult? Function( String? error)?  joining,TResult? Function()?  working,TResult? Function( String code,  bool needsReply,  String? confirmation,  String? error)?  exchanging,TResult? Function( String confirmation,  List<String> log)?  connected,TResult? Function()?  lost,}) {final _that = this;
switch (_that) {
case ConnectIdle() when idle != null:
return idle(_that.error);case ConnectJoining() when joining != null:
return joining(_that.error);case ConnectWorking() when working != null:
return working();case ConnectExchanging() when exchanging != null:
return exchanging(_that.code,_that.needsReply,_that.confirmation,_that.error);case ConnectConnected() when connected != null:
return connected(_that.confirmation,_that.log);case ConnectLost() when lost != null:
return lost();case _:
  return null;

}
}

}

/// @nodoc


class ConnectIdle implements ConnectState {
  const ConnectIdle({this.error});
  

 final  String? error;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectIdleCopyWith<ConnectIdle> get copyWith => _$ConnectIdleCopyWithImpl<ConnectIdle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectIdle&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,error);
}

@override
String toString() {
    return 'ConnectState.idle(error: $error)';
}


}

/// @nodoc
abstract mixin class $ConnectIdleCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectIdleCopyWith(ConnectIdle value, $Res Function(ConnectIdle) _then) = _$ConnectIdleCopyWithImpl;
@useResult
$Res call({
 String? error
});




}
/// @nodoc
class _$ConnectIdleCopyWithImpl<$Res>
    implements $ConnectIdleCopyWith<$Res> {
  _$ConnectIdleCopyWithImpl(this._self, this._then);

  final ConnectIdle _self;
  final $Res Function(ConnectIdle) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = freezed,}) {
  return _then(ConnectIdle(
error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ConnectJoining implements ConnectState {
  const ConnectJoining({this.error});
  

 final  String? error;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectJoiningCopyWith<ConnectJoining> get copyWith => _$ConnectJoiningCopyWithImpl<ConnectJoining>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectJoining&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,error);
}

@override
String toString() {
    return 'ConnectState.joining(error: $error)';
}


}

/// @nodoc
abstract mixin class $ConnectJoiningCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectJoiningCopyWith(ConnectJoining value, $Res Function(ConnectJoining) _then) = _$ConnectJoiningCopyWithImpl;
@useResult
$Res call({
 String? error
});




}
/// @nodoc
class _$ConnectJoiningCopyWithImpl<$Res>
    implements $ConnectJoiningCopyWith<$Res> {
  _$ConnectJoiningCopyWithImpl(this._self, this._then);

  final ConnectJoining _self;
  final $Res Function(ConnectJoining) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = freezed,}) {
  return _then(ConnectJoining(
error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ConnectWorking implements ConnectState {
  const ConnectWorking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectWorking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConnectState.working()';
}


}




/// @nodoc


class ConnectExchanging implements ConnectState {
  const ConnectExchanging(this.code, {required this.needsReply, this.confirmation, this.error});
  

 final  String code;
 final  bool needsReply;
 final  String? confirmation;
 final  String? error;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectExchangingCopyWith<ConnectExchanging> get copyWith => _$ConnectExchangingCopyWithImpl<ConnectExchanging>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectExchanging&&(identical(other.code, code) || other.code == code)&&(identical(other.needsReply, needsReply) || other.needsReply == needsReply)&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,needsReply,confirmation,error);
}

@override
String toString() {
    return 'ConnectState.exchanging(code: $code, needsReply: $needsReply, confirmation: $confirmation, error: $error)';
}


}

/// @nodoc
abstract mixin class $ConnectExchangingCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectExchangingCopyWith(ConnectExchanging value, $Res Function(ConnectExchanging) _then) = _$ConnectExchangingCopyWithImpl;
@useResult
$Res call({
 String code, bool needsReply, String? confirmation, String? error
});




}
/// @nodoc
class _$ConnectExchangingCopyWithImpl<$Res>
    implements $ConnectExchangingCopyWith<$Res> {
  _$ConnectExchangingCopyWithImpl(this._self, this._then);

  final ConnectExchanging _self;
  final $Res Function(ConnectExchanging) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? needsReply = null,Object? confirmation = freezed,Object? error = freezed,}) {
  return _then(ConnectExchanging(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,needsReply: null == needsReply ? _self.needsReply : needsReply // ignore: cast_nullable_to_non_nullable
as bool,confirmation: freezed == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ConnectConnected implements ConnectState {
  const ConnectConnected(this.confirmation,  List<String> log): _log = log;
  

 final  String confirmation;
 final  List<String> _log;
 List<String> get log {
  if (_log is EqualUnmodifiableListView) return _log;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_log);
}


/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectConnectedCopyWith<ConnectConnected> get copyWith => _$ConnectConnectedCopyWithImpl<ConnectConnected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectConnected&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&const DeepCollectionEquality().equals(other.log, _log));
}


@override
int get hashCode {
    return Object.hash(runtimeType,confirmation,const DeepCollectionEquality().hash(_log));
}

@override
String toString() {
    return 'ConnectState.connected(confirmation: $confirmation, log: $log)';
}


}

/// @nodoc
abstract mixin class $ConnectConnectedCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectConnectedCopyWith(ConnectConnected value, $Res Function(ConnectConnected) _then) = _$ConnectConnectedCopyWithImpl;
@useResult
$Res call({
 String confirmation, List<String> log
});




}
/// @nodoc
class _$ConnectConnectedCopyWithImpl<$Res>
    implements $ConnectConnectedCopyWith<$Res> {
  _$ConnectConnectedCopyWithImpl(this._self, this._then);

  final ConnectConnected _self;
  final $Res Function(ConnectConnected) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? confirmation = null,Object? log = null,}) {
  return _then(ConnectConnected(
null == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as String,null == log ? _self._log : log // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc


class ConnectLost implements ConnectState {
  const ConnectLost();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectLost);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConnectState.lost()';
}


}




// dart format on
