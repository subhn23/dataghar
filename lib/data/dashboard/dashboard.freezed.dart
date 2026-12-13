// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WidgetSpec {

 String get title; WidgetType get type; String get sheet; String? get groupBy;/// Divides each bar by a second column.
 String? get splitBy; Measure get measure; String? get measureColumn;/// Column name to accepted normalized values.
 Map<String, List<String>> get filters;
/// Create a copy of WidgetSpec
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WidgetSpecCopyWith<WidgetSpec> get copyWith => _$WidgetSpecCopyWithImpl<WidgetSpec>(this as WidgetSpec, _$identity);

  /// Serializes this WidgetSpec to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WidgetSpec;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WidgetSpec&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.sheet, _this.sheet) || other.sheet == _this.sheet)&&(identical(other.groupBy, _this.groupBy) || other.groupBy == _this.groupBy)&&(identical(other.splitBy, _this.splitBy) || other.splitBy == _this.splitBy)&&(identical(other.measure, _this.measure) || other.measure == _this.measure)&&(identical(other.measureColumn, _this.measureColumn) || other.measureColumn == _this.measureColumn)&&const DeepCollectionEquality().equals(other.filters, _this.filters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WidgetSpec;
  return Object.hash(runtimeType,_this.title,_this.type,_this.sheet,_this.groupBy,_this.splitBy,_this.measure,_this.measureColumn,const DeepCollectionEquality().hash(_this.filters));
}

@override
String toString() {
  final _this = this as WidgetSpec;
  return 'WidgetSpec(title: ${_this.title}, type: ${_this.type}, sheet: ${_this.sheet}, groupBy: ${_this.groupBy}, splitBy: ${_this.splitBy}, measure: ${_this.measure}, measureColumn: ${_this.measureColumn}, filters: ${_this.filters})';
}


}

/// @nodoc
abstract mixin class $WidgetSpecCopyWith<$Res>  {
  factory $WidgetSpecCopyWith(WidgetSpec value, $Res Function(WidgetSpec) _then) = _$WidgetSpecCopyWithImpl;
@useResult
$Res call({
 String title, WidgetType type, String sheet, String? groupBy, String? splitBy, Measure measure, String? measureColumn, Map<String, List<String>> filters
});




}
/// @nodoc
class _$WidgetSpecCopyWithImpl<$Res>
    implements $WidgetSpecCopyWith<$Res> {
  _$WidgetSpecCopyWithImpl(this._self, this._then);

  final WidgetSpec _self;
  final $Res Function(WidgetSpec) _then;

/// Create a copy of WidgetSpec
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? type = null,Object? sheet = null,Object? groupBy = freezed,Object? splitBy = freezed,Object? measure = null,Object? measureColumn = freezed,Object? filters = null,}) {
  return _then(WidgetSpec(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as WidgetType,sheet: null == sheet ? _self.sheet : sheet // ignore: cast_nullable_to_non_nullable
as String,groupBy: freezed == groupBy ? _self.groupBy : groupBy // ignore: cast_nullable_to_non_nullable
as String?,splitBy: freezed == splitBy ? _self.splitBy : splitBy // ignore: cast_nullable_to_non_nullable
as String?,measure: null == measure ? _self.measure : measure // ignore: cast_nullable_to_non_nullable
as Measure,measureColumn: freezed == measureColumn ? _self.measureColumn : measureColumn // ignore: cast_nullable_to_non_nullable
as String?,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}

}


/// Adds pattern-matching-related methods to [WidgetSpec].
extension WidgetSpecPatterns on WidgetSpec {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WidgetSpec value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WidgetSpec() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WidgetSpec value)  $default,){
final _that = this;
switch (_that) {
case _WidgetSpec():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WidgetSpec value)?  $default,){
final _that = this;
switch (_that) {
case _WidgetSpec() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  WidgetType type,  String sheet,  String? groupBy,  String? splitBy,  Measure measure,  String? measureColumn,  Map<String, List<String>> filters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WidgetSpec() when $default != null:
return $default(_that.title,_that.type,_that.sheet,_that.groupBy,_that.splitBy,_that.measure,_that.measureColumn,_that.filters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  WidgetType type,  String sheet,  String? groupBy,  String? splitBy,  Measure measure,  String? measureColumn,  Map<String, List<String>> filters)  $default,) {final _that = this;
switch (_that) {
case _WidgetSpec():
return $default(_that.title,_that.type,_that.sheet,_that.groupBy,_that.splitBy,_that.measure,_that.measureColumn,_that.filters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  WidgetType type,  String sheet,  String? groupBy,  String? splitBy,  Measure measure,  String? measureColumn,  Map<String, List<String>> filters)?  $default,) {final _that = this;
switch (_that) {
case _WidgetSpec() when $default != null:
return $default(_that.title,_that.type,_that.sheet,_that.groupBy,_that.splitBy,_that.measure,_that.measureColumn,_that.filters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WidgetSpec implements WidgetSpec {
  const _WidgetSpec({required this.title, required this.type, required this.sheet, this.groupBy, this.splitBy, this.measure = Measure.count, this.measureColumn,  Map<String, List<String>> filters = const <String, List<String>>{}}): _filters = filters;
  factory _WidgetSpec.fromJson(Map<String, dynamic> json) => _$WidgetSpecFromJson(json);

@override final  String title;
@override final  WidgetType type;
@override final  String sheet;
@override final  String? groupBy;
/// Divides each bar by a second column.
@override final  String? splitBy;
@override@JsonKey() final  Measure measure;
@override final  String? measureColumn;
/// Column name to accepted normalized values.
 final  Map<String, List<String>> _filters;
/// Column name to accepted normalized values.
@override@JsonKey() Map<String, List<String>> get filters {
  if (_filters is EqualUnmodifiableMapView) return _filters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_filters);
}


/// Create a copy of WidgetSpec
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WidgetSpecCopyWith<_WidgetSpec> get copyWith => __$WidgetSpecCopyWithImpl<_WidgetSpec>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WidgetSpecToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WidgetSpec&&(identical(other.title, title) || other.title == title)&&(identical(other.type, type) || other.type == type)&&(identical(other.sheet, sheet) || other.sheet == sheet)&&(identical(other.groupBy, groupBy) || other.groupBy == groupBy)&&(identical(other.splitBy, splitBy) || other.splitBy == splitBy)&&(identical(other.measure, measure) || other.measure == measure)&&(identical(other.measureColumn, measureColumn) || other.measureColumn == measureColumn)&&const DeepCollectionEquality().equals(other.filters, _filters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,type,sheet,groupBy,splitBy,measure,measureColumn,const DeepCollectionEquality().hash(_filters));
}

@override
String toString() {
    return 'WidgetSpec(title: $title, type: $type, sheet: $sheet, groupBy: $groupBy, splitBy: $splitBy, measure: $measure, measureColumn: $measureColumn, filters: $filters)';
}


}

/// @nodoc
abstract mixin class _$WidgetSpecCopyWith<$Res> implements $WidgetSpecCopyWith<$Res> {
  factory _$WidgetSpecCopyWith(_WidgetSpec value, $Res Function(_WidgetSpec) _then) = __$WidgetSpecCopyWithImpl;
@override @useResult
$Res call({
 String title, WidgetType type, String sheet, String? groupBy, String? splitBy, Measure measure, String? measureColumn, Map<String, List<String>> filters
});




}
/// @nodoc
class __$WidgetSpecCopyWithImpl<$Res>
    implements _$WidgetSpecCopyWith<$Res> {
  __$WidgetSpecCopyWithImpl(this._self, this._then);

  final _WidgetSpec _self;
  final $Res Function(_WidgetSpec) _then;

/// Create a copy of WidgetSpec
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? type = null,Object? sheet = null,Object? groupBy = freezed,Object? splitBy = freezed,Object? measure = null,Object? measureColumn = freezed,Object? filters = null,}) {
  return _then(_WidgetSpec(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as WidgetType,sheet: null == sheet ? _self.sheet : sheet // ignore: cast_nullable_to_non_nullable
as String,groupBy: freezed == groupBy ? _self.groupBy : groupBy // ignore: cast_nullable_to_non_nullable
as String?,splitBy: freezed == splitBy ? _self.splitBy : splitBy // ignore: cast_nullable_to_non_nullable
as String?,measure: null == measure ? _self.measure : measure // ignore: cast_nullable_to_non_nullable
as Measure,measureColumn: freezed == measureColumn ? _self.measureColumn : measureColumn // ignore: cast_nullable_to_non_nullable
as String?,filters: null == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}


}


/// @nodoc
mixin _$DashboardConfig {

 List<WidgetSpec> get widgets;
/// Create a copy of DashboardConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardConfigCopyWith<DashboardConfig> get copyWith => _$DashboardConfigCopyWithImpl<DashboardConfig>(this as DashboardConfig, _$identity);

  /// Serializes this DashboardConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardConfig&&const DeepCollectionEquality().equals(other.widgets, _this.widgets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardConfig;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.widgets));
}

@override
String toString() {
  final _this = this as DashboardConfig;
  return 'DashboardConfig(widgets: ${_this.widgets})';
}


}

/// @nodoc
abstract mixin class $DashboardConfigCopyWith<$Res>  {
  factory $DashboardConfigCopyWith(DashboardConfig value, $Res Function(DashboardConfig) _then) = _$DashboardConfigCopyWithImpl;
@useResult
$Res call({
 List<WidgetSpec> widgets
});




}
/// @nodoc
class _$DashboardConfigCopyWithImpl<$Res>
    implements $DashboardConfigCopyWith<$Res> {
  _$DashboardConfigCopyWithImpl(this._self, this._then);

  final DashboardConfig _self;
  final $Res Function(DashboardConfig) _then;

/// Create a copy of DashboardConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? widgets = null,}) {
  return _then(DashboardConfig(
widgets: null == widgets ? _self.widgets : widgets // ignore: cast_nullable_to_non_nullable
as List<WidgetSpec>,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardConfig].
extension DashboardConfigPatterns on DashboardConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardConfig value)  $default,){
final _that = this;
switch (_that) {
case _DashboardConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardConfig value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<WidgetSpec> widgets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardConfig() when $default != null:
return $default(_that.widgets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<WidgetSpec> widgets)  $default,) {final _that = this;
switch (_that) {
case _DashboardConfig():
return $default(_that.widgets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<WidgetSpec> widgets)?  $default,) {final _that = this;
switch (_that) {
case _DashboardConfig() when $default != null:
return $default(_that.widgets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardConfig implements DashboardConfig {
  const _DashboardConfig({ List<WidgetSpec> widgets = const <WidgetSpec>[]}): _widgets = widgets;
  factory _DashboardConfig.fromJson(Map<String, dynamic> json) => _$DashboardConfigFromJson(json);

 final  List<WidgetSpec> _widgets;
@override@JsonKey() List<WidgetSpec> get widgets {
  if (_widgets is EqualUnmodifiableListView) return _widgets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_widgets);
}


/// Create a copy of DashboardConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardConfigCopyWith<_DashboardConfig> get copyWith => __$DashboardConfigCopyWithImpl<_DashboardConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardConfig&&const DeepCollectionEquality().equals(other.widgets, _widgets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_widgets));
}

@override
String toString() {
    return 'DashboardConfig(widgets: $widgets)';
}


}

/// @nodoc
abstract mixin class _$DashboardConfigCopyWith<$Res> implements $DashboardConfigCopyWith<$Res> {
  factory _$DashboardConfigCopyWith(_DashboardConfig value, $Res Function(_DashboardConfig) _then) = __$DashboardConfigCopyWithImpl;
@override @useResult
$Res call({
 List<WidgetSpec> widgets
});




}
/// @nodoc
class __$DashboardConfigCopyWithImpl<$Res>
    implements _$DashboardConfigCopyWith<$Res> {
  __$DashboardConfigCopyWithImpl(this._self, this._then);

  final _DashboardConfig _self;
  final $Res Function(_DashboardConfig) _then;

/// Create a copy of DashboardConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? widgets = null,}) {
  return _then(_DashboardConfig(
widgets: null == widgets ? _self._widgets : widgets // ignore: cast_nullable_to_non_nullable
as List<WidgetSpec>,
  ));
}


}

// dart format on
