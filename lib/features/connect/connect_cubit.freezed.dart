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
mixin _$TransferStatus {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferStatus()';
}


}

/// @nodoc
class $TransferStatusCopyWith<$Res>  {
$TransferStatusCopyWith(TransferStatus _, $Res Function(TransferStatus) __);
}


/// Adds pattern-matching-related methods to [TransferStatus].
extension TransferStatusPatterns on TransferStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TransferIdle value)?  idle,TResult Function( TransferWorking value)?  working,TResult Function( TransferIncoming value)?  incoming,TResult Function( TransferReplace value)?  replace,TResult Function( TransferTarget value)?  target,TResult Function( TransferDone value)?  done,TResult Function( TransferFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TransferIdle() when idle != null:
return idle(_that);case TransferWorking() when working != null:
return working(_that);case TransferIncoming() when incoming != null:
return incoming(_that);case TransferReplace() when replace != null:
return replace(_that);case TransferTarget() when target != null:
return target(_that);case TransferDone() when done != null:
return done(_that);case TransferFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TransferIdle value)  idle,required TResult Function( TransferWorking value)  working,required TResult Function( TransferIncoming value)  incoming,required TResult Function( TransferReplace value)  replace,required TResult Function( TransferTarget value)  target,required TResult Function( TransferDone value)  done,required TResult Function( TransferFailed value)  failed,}){
final _that = this;
switch (_that) {
case TransferIdle():
return idle(_that);case TransferWorking():
return working(_that);case TransferIncoming():
return incoming(_that);case TransferReplace():
return replace(_that);case TransferTarget():
return target(_that);case TransferDone():
return done(_that);case TransferFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TransferIdle value)?  idle,TResult? Function( TransferWorking value)?  working,TResult? Function( TransferIncoming value)?  incoming,TResult? Function( TransferReplace value)?  replace,TResult? Function( TransferTarget value)?  target,TResult? Function( TransferDone value)?  done,TResult? Function( TransferFailed value)?  failed,}){
final _that = this;
switch (_that) {
case TransferIdle() when idle != null:
return idle(_that);case TransferWorking() when working != null:
return working(_that);case TransferIncoming() when incoming != null:
return incoming(_that);case TransferReplace() when replace != null:
return replace(_that);case TransferTarget() when target != null:
return target(_that);case TransferDone() when done != null:
return done(_that);case TransferFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( String label,  double? fraction)?  working,TResult Function( Offered offer)?  incoming,TResult Function( String name)?  replace,TResult Function( String name)?  target,TResult Function( String message)?  done,TResult Function( String message)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TransferIdle() when idle != null:
return idle();case TransferWorking() when working != null:
return working(_that.label,_that.fraction);case TransferIncoming() when incoming != null:
return incoming(_that.offer);case TransferReplace() when replace != null:
return replace(_that.name);case TransferTarget() when target != null:
return target(_that.name);case TransferDone() when done != null:
return done(_that.message);case TransferFailed() when failed != null:
return failed(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( String label,  double? fraction)  working,required TResult Function( Offered offer)  incoming,required TResult Function( String name)  replace,required TResult Function( String name)  target,required TResult Function( String message)  done,required TResult Function( String message)  failed,}) {final _that = this;
switch (_that) {
case TransferIdle():
return idle();case TransferWorking():
return working(_that.label,_that.fraction);case TransferIncoming():
return incoming(_that.offer);case TransferReplace():
return replace(_that.name);case TransferTarget():
return target(_that.name);case TransferDone():
return done(_that.message);case TransferFailed():
return failed(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( String label,  double? fraction)?  working,TResult? Function( Offered offer)?  incoming,TResult? Function( String name)?  replace,TResult? Function( String name)?  target,TResult? Function( String message)?  done,TResult? Function( String message)?  failed,}) {final _that = this;
switch (_that) {
case TransferIdle() when idle != null:
return idle();case TransferWorking() when working != null:
return working(_that.label,_that.fraction);case TransferIncoming() when incoming != null:
return incoming(_that.offer);case TransferReplace() when replace != null:
return replace(_that.name);case TransferTarget() when target != null:
return target(_that.name);case TransferDone() when done != null:
return done(_that.message);case TransferFailed() when failed != null:
return failed(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class TransferIdle implements TransferStatus {
  const TransferIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferStatus.idle()';
}


}




/// @nodoc


class TransferWorking implements TransferStatus {
  const TransferWorking(this.label, [this.fraction]);
  

 final  String label;
 final  double? fraction;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferWorkingCopyWith<TransferWorking> get copyWith => _$TransferWorkingCopyWithImpl<TransferWorking>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferWorking&&(identical(other.label, label) || other.label == label)&&(identical(other.fraction, fraction) || other.fraction == fraction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,fraction);
}

@override
String toString() {
    return 'TransferStatus.working(label: $label, fraction: $fraction)';
}


}

/// @nodoc
abstract mixin class $TransferWorkingCopyWith<$Res> implements $TransferStatusCopyWith<$Res> {
  factory $TransferWorkingCopyWith(TransferWorking value, $Res Function(TransferWorking) _then) = _$TransferWorkingCopyWithImpl;
@useResult
$Res call({
 String label, double? fraction
});




}
/// @nodoc
class _$TransferWorkingCopyWithImpl<$Res>
    implements $TransferWorkingCopyWith<$Res> {
  _$TransferWorkingCopyWithImpl(this._self, this._then);

  final TransferWorking _self;
  final $Res Function(TransferWorking) _then;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? label = null,Object? fraction = freezed,}) {
  return _then(TransferWorking(
null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,freezed == fraction ? _self.fraction : fraction // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc


class TransferIncoming implements TransferStatus {
  const TransferIncoming(this.offer);
  

 final  Offered offer;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferIncomingCopyWith<TransferIncoming> get copyWith => _$TransferIncomingCopyWithImpl<TransferIncoming>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferIncoming&&(identical(other.offer, offer) || other.offer == offer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,offer);
}

@override
String toString() {
    return 'TransferStatus.incoming(offer: $offer)';
}


}

/// @nodoc
abstract mixin class $TransferIncomingCopyWith<$Res> implements $TransferStatusCopyWith<$Res> {
  factory $TransferIncomingCopyWith(TransferIncoming value, $Res Function(TransferIncoming) _then) = _$TransferIncomingCopyWithImpl;
@useResult
$Res call({
 Offered offer
});




}
/// @nodoc
class _$TransferIncomingCopyWithImpl<$Res>
    implements $TransferIncomingCopyWith<$Res> {
  _$TransferIncomingCopyWithImpl(this._self, this._then);

  final TransferIncoming _self;
  final $Res Function(TransferIncoming) _then;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? offer = null,}) {
  return _then(TransferIncoming(
null == offer ? _self.offer : offer // ignore: cast_nullable_to_non_nullable
as Offered,
  ));
}


}

/// @nodoc


class TransferReplace implements TransferStatus {
  const TransferReplace(this.name);
  

 final  String name;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferReplaceCopyWith<TransferReplace> get copyWith => _$TransferReplaceCopyWithImpl<TransferReplace>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferReplace&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'TransferStatus.replace(name: $name)';
}


}

/// @nodoc
abstract mixin class $TransferReplaceCopyWith<$Res> implements $TransferStatusCopyWith<$Res> {
  factory $TransferReplaceCopyWith(TransferReplace value, $Res Function(TransferReplace) _then) = _$TransferReplaceCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$TransferReplaceCopyWithImpl<$Res>
    implements $TransferReplaceCopyWith<$Res> {
  _$TransferReplaceCopyWithImpl(this._self, this._then);

  final TransferReplace _self;
  final $Res Function(TransferReplace) _then;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(TransferReplace(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TransferTarget implements TransferStatus {
  const TransferTarget(this.name);
  

 final  String name;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferTargetCopyWith<TransferTarget> get copyWith => _$TransferTargetCopyWithImpl<TransferTarget>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferTarget&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'TransferStatus.target(name: $name)';
}


}

/// @nodoc
abstract mixin class $TransferTargetCopyWith<$Res> implements $TransferStatusCopyWith<$Res> {
  factory $TransferTargetCopyWith(TransferTarget value, $Res Function(TransferTarget) _then) = _$TransferTargetCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$TransferTargetCopyWithImpl<$Res>
    implements $TransferTargetCopyWith<$Res> {
  _$TransferTargetCopyWithImpl(this._self, this._then);

  final TransferTarget _self;
  final $Res Function(TransferTarget) _then;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(TransferTarget(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TransferDone implements TransferStatus {
  const TransferDone(this.message);
  

 final  String message;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferDoneCopyWith<TransferDone> get copyWith => _$TransferDoneCopyWithImpl<TransferDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferDone&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'TransferStatus.done(message: $message)';
}


}

/// @nodoc
abstract mixin class $TransferDoneCopyWith<$Res> implements $TransferStatusCopyWith<$Res> {
  factory $TransferDoneCopyWith(TransferDone value, $Res Function(TransferDone) _then) = _$TransferDoneCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$TransferDoneCopyWithImpl<$Res>
    implements $TransferDoneCopyWith<$Res> {
  _$TransferDoneCopyWithImpl(this._self, this._then);

  final TransferDone _self;
  final $Res Function(TransferDone) _then;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(TransferDone(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TransferFailed implements TransferStatus {
  const TransferFailed(this.message);
  

 final  String message;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferFailedCopyWith<TransferFailed> get copyWith => _$TransferFailedCopyWithImpl<TransferFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferFailed&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'TransferStatus.failed(message: $message)';
}


}

/// @nodoc
abstract mixin class $TransferFailedCopyWith<$Res> implements $TransferStatusCopyWith<$Res> {
  factory $TransferFailedCopyWith(TransferFailed value, $Res Function(TransferFailed) _then) = _$TransferFailedCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$TransferFailedCopyWithImpl<$Res>
    implements $TransferFailedCopyWith<$Res> {
  _$TransferFailedCopyWithImpl(this._self, this._then);

  final TransferFailed _self;
  final $Res Function(TransferFailed) _then;

/// Create a copy of TransferStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(TransferFailed(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ConnectIdle value)?  idle,TResult Function( ConnectIncomingPair value)?  incomingPair,TResult Function( ConnectJoining value)?  joining,TResult Function( ConnectWorking value)?  working,TResult Function( ConnectHosting value)?  hosting,TResult Function( ConnectPinRequired value)?  pinRequired,TResult Function( ConnectExchanging value)?  exchanging,TResult Function( ConnectConnected value)?  connected,TResult Function( ConnectLost value)?  lost,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ConnectIdle() when idle != null:
return idle(_that);case ConnectIncomingPair() when incomingPair != null:
return incomingPair(_that);case ConnectJoining() when joining != null:
return joining(_that);case ConnectWorking() when working != null:
return working(_that);case ConnectHosting() when hosting != null:
return hosting(_that);case ConnectPinRequired() when pinRequired != null:
return pinRequired(_that);case ConnectExchanging() when exchanging != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ConnectIdle value)  idle,required TResult Function( ConnectIncomingPair value)  incomingPair,required TResult Function( ConnectJoining value)  joining,required TResult Function( ConnectWorking value)  working,required TResult Function( ConnectHosting value)  hosting,required TResult Function( ConnectPinRequired value)  pinRequired,required TResult Function( ConnectExchanging value)  exchanging,required TResult Function( ConnectConnected value)  connected,required TResult Function( ConnectLost value)  lost,}){
final _that = this;
switch (_that) {
case ConnectIdle():
return idle(_that);case ConnectIncomingPair():
return incomingPair(_that);case ConnectJoining():
return joining(_that);case ConnectWorking():
return working(_that);case ConnectHosting():
return hosting(_that);case ConnectPinRequired():
return pinRequired(_that);case ConnectExchanging():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ConnectIdle value)?  idle,TResult? Function( ConnectIncomingPair value)?  incomingPair,TResult? Function( ConnectJoining value)?  joining,TResult? Function( ConnectWorking value)?  working,TResult? Function( ConnectHosting value)?  hosting,TResult? Function( ConnectPinRequired value)?  pinRequired,TResult? Function( ConnectExchanging value)?  exchanging,TResult? Function( ConnectConnected value)?  connected,TResult? Function( ConnectLost value)?  lost,}){
final _that = this;
switch (_that) {
case ConnectIdle() when idle != null:
return idle(_that);case ConnectIncomingPair() when incomingPair != null:
return incomingPair(_that);case ConnectJoining() when joining != null:
return joining(_that);case ConnectWorking() when working != null:
return working(_that);case ConnectHosting() when hosting != null:
return hosting(_that);case ConnectPinRequired() when pinRequired != null:
return pinRequired(_that);case ConnectExchanging() when exchanging != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? error,  List<NearbyDevice> nearby)?  idle,TResult Function( String peerName)?  incomingPair,TResult Function( String? error)?  joining,TResult Function()?  working,TResult Function( String code,  String pin)?  hosting,TResult Function( String url,  String? error)?  pinRequired,TResult Function( String code,  bool needsReply,  String? confirmation,  String? error)?  exchanging,TResult Function( String confirmation,  List<Dataset> datasets,  bool verified,  TransferStatus transfer)?  connected,TResult Function( String? message)?  lost,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ConnectIdle() when idle != null:
return idle(_that.error,_that.nearby);case ConnectIncomingPair() when incomingPair != null:
return incomingPair(_that.peerName);case ConnectJoining() when joining != null:
return joining(_that.error);case ConnectWorking() when working != null:
return working();case ConnectHosting() when hosting != null:
return hosting(_that.code,_that.pin);case ConnectPinRequired() when pinRequired != null:
return pinRequired(_that.url,_that.error);case ConnectExchanging() when exchanging != null:
return exchanging(_that.code,_that.needsReply,_that.confirmation,_that.error);case ConnectConnected() when connected != null:
return connected(_that.confirmation,_that.datasets,_that.verified,_that.transfer);case ConnectLost() when lost != null:
return lost(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? error,  List<NearbyDevice> nearby)  idle,required TResult Function( String peerName)  incomingPair,required TResult Function( String? error)  joining,required TResult Function()  working,required TResult Function( String code,  String pin)  hosting,required TResult Function( String url,  String? error)  pinRequired,required TResult Function( String code,  bool needsReply,  String? confirmation,  String? error)  exchanging,required TResult Function( String confirmation,  List<Dataset> datasets,  bool verified,  TransferStatus transfer)  connected,required TResult Function( String? message)  lost,}) {final _that = this;
switch (_that) {
case ConnectIdle():
return idle(_that.error,_that.nearby);case ConnectIncomingPair():
return incomingPair(_that.peerName);case ConnectJoining():
return joining(_that.error);case ConnectWorking():
return working();case ConnectHosting():
return hosting(_that.code,_that.pin);case ConnectPinRequired():
return pinRequired(_that.url,_that.error);case ConnectExchanging():
return exchanging(_that.code,_that.needsReply,_that.confirmation,_that.error);case ConnectConnected():
return connected(_that.confirmation,_that.datasets,_that.verified,_that.transfer);case ConnectLost():
return lost(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? error,  List<NearbyDevice> nearby)?  idle,TResult? Function( String peerName)?  incomingPair,TResult? Function( String? error)?  joining,TResult? Function()?  working,TResult? Function( String code,  String pin)?  hosting,TResult? Function( String url,  String? error)?  pinRequired,TResult? Function( String code,  bool needsReply,  String? confirmation,  String? error)?  exchanging,TResult? Function( String confirmation,  List<Dataset> datasets,  bool verified,  TransferStatus transfer)?  connected,TResult? Function( String? message)?  lost,}) {final _that = this;
switch (_that) {
case ConnectIdle() when idle != null:
return idle(_that.error,_that.nearby);case ConnectIncomingPair() when incomingPair != null:
return incomingPair(_that.peerName);case ConnectJoining() when joining != null:
return joining(_that.error);case ConnectWorking() when working != null:
return working();case ConnectHosting() when hosting != null:
return hosting(_that.code,_that.pin);case ConnectPinRequired() when pinRequired != null:
return pinRequired(_that.url,_that.error);case ConnectExchanging() when exchanging != null:
return exchanging(_that.code,_that.needsReply,_that.confirmation,_that.error);case ConnectConnected() when connected != null:
return connected(_that.confirmation,_that.datasets,_that.verified,_that.transfer);case ConnectLost() when lost != null:
return lost(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class ConnectIdle implements ConnectState {
  const ConnectIdle({this.error,  List<NearbyDevice> nearby = const <NearbyDevice>[]}): _nearby = nearby;
  

 final  String? error;
 final  List<NearbyDevice> _nearby;
@JsonKey() List<NearbyDevice> get nearby {
  if (_nearby is EqualUnmodifiableListView) return _nearby;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_nearby);
}


/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectIdleCopyWith<ConnectIdle> get copyWith => _$ConnectIdleCopyWithImpl<ConnectIdle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectIdle&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other.nearby, _nearby));
}


@override
int get hashCode {
    return Object.hash(runtimeType,error,const DeepCollectionEquality().hash(_nearby));
}

@override
String toString() {
    return 'ConnectState.idle(error: $error, nearby: $nearby)';
}


}

/// @nodoc
abstract mixin class $ConnectIdleCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectIdleCopyWith(ConnectIdle value, $Res Function(ConnectIdle) _then) = _$ConnectIdleCopyWithImpl;
@useResult
$Res call({
 String? error, List<NearbyDevice> nearby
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
@pragma('vm:prefer-inline') $Res call({Object? error = freezed,Object? nearby = null,}) {
  return _then(ConnectIdle(
error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,nearby: null == nearby ? _self._nearby : nearby // ignore: cast_nullable_to_non_nullable
as List<NearbyDevice>,
  ));
}


}

/// @nodoc


class ConnectIncomingPair implements ConnectState {
  const ConnectIncomingPair(this.peerName);
  

 final  String peerName;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectIncomingPairCopyWith<ConnectIncomingPair> get copyWith => _$ConnectIncomingPairCopyWithImpl<ConnectIncomingPair>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectIncomingPair&&(identical(other.peerName, peerName) || other.peerName == peerName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,peerName);
}

@override
String toString() {
    return 'ConnectState.incomingPair(peerName: $peerName)';
}


}

/// @nodoc
abstract mixin class $ConnectIncomingPairCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectIncomingPairCopyWith(ConnectIncomingPair value, $Res Function(ConnectIncomingPair) _then) = _$ConnectIncomingPairCopyWithImpl;
@useResult
$Res call({
 String peerName
});




}
/// @nodoc
class _$ConnectIncomingPairCopyWithImpl<$Res>
    implements $ConnectIncomingPairCopyWith<$Res> {
  _$ConnectIncomingPairCopyWithImpl(this._self, this._then);

  final ConnectIncomingPair _self;
  final $Res Function(ConnectIncomingPair) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? peerName = null,}) {
  return _then(ConnectIncomingPair(
null == peerName ? _self.peerName : peerName // ignore: cast_nullable_to_non_nullable
as String,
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


class ConnectHosting implements ConnectState {
  const ConnectHosting(this.code, this.pin);
  

 final  String code;
 final  String pin;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectHostingCopyWith<ConnectHosting> get copyWith => _$ConnectHostingCopyWithImpl<ConnectHosting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectHosting&&(identical(other.code, code) || other.code == code)&&(identical(other.pin, pin) || other.pin == pin));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,pin);
}

@override
String toString() {
    return 'ConnectState.hosting(code: $code, pin: $pin)';
}


}

/// @nodoc
abstract mixin class $ConnectHostingCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectHostingCopyWith(ConnectHosting value, $Res Function(ConnectHosting) _then) = _$ConnectHostingCopyWithImpl;
@useResult
$Res call({
 String code, String pin
});




}
/// @nodoc
class _$ConnectHostingCopyWithImpl<$Res>
    implements $ConnectHostingCopyWith<$Res> {
  _$ConnectHostingCopyWithImpl(this._self, this._then);

  final ConnectHosting _self;
  final $Res Function(ConnectHosting) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? pin = null,}) {
  return _then(ConnectHosting(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,null == pin ? _self.pin : pin // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ConnectPinRequired implements ConnectState {
  const ConnectPinRequired(this.url, {this.error});
  

 final  String url;
 final  String? error;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectPinRequiredCopyWith<ConnectPinRequired> get copyWith => _$ConnectPinRequiredCopyWithImpl<ConnectPinRequired>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectPinRequired&&(identical(other.url, url) || other.url == url)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,error);
}

@override
String toString() {
    return 'ConnectState.pinRequired(url: $url, error: $error)';
}


}

/// @nodoc
abstract mixin class $ConnectPinRequiredCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectPinRequiredCopyWith(ConnectPinRequired value, $Res Function(ConnectPinRequired) _then) = _$ConnectPinRequiredCopyWithImpl;
@useResult
$Res call({
 String url, String? error
});




}
/// @nodoc
class _$ConnectPinRequiredCopyWithImpl<$Res>
    implements $ConnectPinRequiredCopyWith<$Res> {
  _$ConnectPinRequiredCopyWithImpl(this._self, this._then);

  final ConnectPinRequired _self;
  final $Res Function(ConnectPinRequired) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? url = null,Object? error = freezed,}) {
  return _then(ConnectPinRequired(
null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,
  ));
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
  const ConnectConnected(this.confirmation, {required  List<Dataset> datasets, this.verified = false, this.transfer = const TransferStatus.idle()}): _datasets = datasets;
  

 final  String confirmation;
 final  List<Dataset> _datasets;
 List<Dataset> get datasets {
  if (_datasets is EqualUnmodifiableListView) return _datasets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_datasets);
}

@JsonKey() final  bool verified;
@JsonKey() final  TransferStatus transfer;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectConnectedCopyWith<ConnectConnected> get copyWith => _$ConnectConnectedCopyWithImpl<ConnectConnected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectConnected&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&const DeepCollectionEquality().equals(other.datasets, _datasets)&&(identical(other.verified, verified) || other.verified == verified)&&(identical(other.transfer, transfer) || other.transfer == transfer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,confirmation,const DeepCollectionEquality().hash(_datasets),verified,transfer);
}

@override
String toString() {
    return 'ConnectState.connected(confirmation: $confirmation, datasets: $datasets, verified: $verified, transfer: $transfer)';
}


}

/// @nodoc
abstract mixin class $ConnectConnectedCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectConnectedCopyWith(ConnectConnected value, $Res Function(ConnectConnected) _then) = _$ConnectConnectedCopyWithImpl;
@useResult
$Res call({
 String confirmation, List<Dataset> datasets, bool verified, TransferStatus transfer
});


$TransferStatusCopyWith<$Res> get transfer;

}
/// @nodoc
class _$ConnectConnectedCopyWithImpl<$Res>
    implements $ConnectConnectedCopyWith<$Res> {
  _$ConnectConnectedCopyWithImpl(this._self, this._then);

  final ConnectConnected _self;
  final $Res Function(ConnectConnected) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? confirmation = null,Object? datasets = null,Object? verified = null,Object? transfer = null,}) {
  return _then(ConnectConnected(
null == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as String,datasets: null == datasets ? _self._datasets : datasets // ignore: cast_nullable_to_non_nullable
as List<Dataset>,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,transfer: null == transfer ? _self.transfer : transfer // ignore: cast_nullable_to_non_nullable
as TransferStatus,
  ));
}

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferStatusCopyWith<$Res> get transfer {
  
  return $TransferStatusCopyWith<$Res>(_self.transfer, (value) {
    return _then(_self.copyWith(transfer: value));
  });
}
}

/// @nodoc


class ConnectLost implements ConnectState {
  const ConnectLost(this.message);
  

 final  String? message;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectLostCopyWith<ConnectLost> get copyWith => _$ConnectLostCopyWithImpl<ConnectLost>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectLost&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'ConnectState.lost(message: $message)';
}


}

/// @nodoc
abstract mixin class $ConnectLostCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectLostCopyWith(ConnectLost value, $Res Function(ConnectLost) _then) = _$ConnectLostCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$ConnectLostCopyWithImpl<$Res>
    implements $ConnectLostCopyWith<$Res> {
  _$ConnectLostCopyWithImpl(this._self, this._then);

  final ConnectLost _self;
  final $Res Function(ConnectLost) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(ConnectLost(
freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
