// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ViewConfig {

 String? get linkedSheetId; String get query;/// Column ids the query looks in; empty means all of them.
 List<String> get queryColumns;/// Column id to accepted normalized values.
 Map<String, List<String>> get filters;
/// Create a copy of ViewConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ViewConfigCopyWith<ViewConfig> get copyWith => _$ViewConfigCopyWithImpl<ViewConfig>(this as ViewConfig, _$identity);

  /// Serializes this ViewConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ViewConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ViewConfig&&(identical(other.linkedSheetId, _this.linkedSheetId) || other.linkedSheetId == _this.linkedSheetId)&&(identical(other.query, _this.query) || other.query == _this.query)&&const DeepCollectionEquality().equals(other.queryColumns, _this.queryColumns)&&const DeepCollectionEquality().equals(other.filters, _this.filters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ViewConfig;
  return Object.hash(runtimeType,_this.linkedSheetId,_this.query,const DeepCollectionEquality().hash(_this.queryColumns),const DeepCollectionEquality().hash(_this.filters));
}

@override
String toString() {
  final _this = this as ViewConfig;
  return 'ViewConfig(linkedSheetId: ${_this.linkedSheetId}, query: ${_this.query}, queryColumns: ${_this.queryColumns}, filters: ${_this.filters})';
}


}

/// @nodoc
abstract mixin class $ViewConfigCopyWith<$Res>  {
  factory $ViewConfigCopyWith(ViewConfig value, $Res Function(ViewConfig) _then) = _$ViewConfigCopyWithImpl;
@useResult
$Res call({
 String? linkedSheetId, String query, List<String> queryColumns, Map<String, List<String>> filters
});




}
/// @nodoc
class _$ViewConfigCopyWithImpl<$Res>
    implements $ViewConfigCopyWith<$Res> {
  _$ViewConfigCopyWithImpl(this._self, this._then);

  final ViewConfig _self;
  final $Res Function(ViewConfig) _then;

/// Create a copy of ViewConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? linkedSheetId = freezed,Object? query = null,Object? queryColumns = null,Object? filters = null,}) {
  return _then(ViewConfig(
linkedSheetId: freezed == linkedSheetId ? _self.linkedSheetId : linkedSheetId // ignore: cast_nullable_to_non_nullable
as String?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,queryColumns: null == queryColumns ? _self.queryColumns : queryColumns // ignore: cast_nullable_to_non_nullable
as List<String>,filters: null == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}

}


/// Adds pattern-matching-related methods to [ViewConfig].
extension ViewConfigPatterns on ViewConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ViewConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ViewConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ViewConfig value)  $default,){
final _that = this;
switch (_that) {
case _ViewConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ViewConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ViewConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? linkedSheetId,  String query,  List<String> queryColumns,  Map<String, List<String>> filters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ViewConfig() when $default != null:
return $default(_that.linkedSheetId,_that.query,_that.queryColumns,_that.filters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? linkedSheetId,  String query,  List<String> queryColumns,  Map<String, List<String>> filters)  $default,) {final _that = this;
switch (_that) {
case _ViewConfig():
return $default(_that.linkedSheetId,_that.query,_that.queryColumns,_that.filters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? linkedSheetId,  String query,  List<String> queryColumns,  Map<String, List<String>> filters)?  $default,) {final _that = this;
switch (_that) {
case _ViewConfig() when $default != null:
return $default(_that.linkedSheetId,_that.query,_that.queryColumns,_that.filters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ViewConfig implements ViewConfig {
  const _ViewConfig({this.linkedSheetId, this.query = '',  List<String> queryColumns = const <String>[],  Map<String, List<String>> filters = const <String, List<String>>{}}): _queryColumns = queryColumns,_filters = filters;
  factory _ViewConfig.fromJson(Map<String, dynamic> json) => _$ViewConfigFromJson(json);

@override final  String? linkedSheetId;
@override@JsonKey() final  String query;
/// Column ids the query looks in; empty means all of them.
 final  List<String> _queryColumns;
/// Column ids the query looks in; empty means all of them.
@override@JsonKey() List<String> get queryColumns {
  if (_queryColumns is EqualUnmodifiableListView) return _queryColumns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_queryColumns);
}

/// Column id to accepted normalized values.
 final  Map<String, List<String>> _filters;
/// Column id to accepted normalized values.
@override@JsonKey() Map<String, List<String>> get filters {
  if (_filters is EqualUnmodifiableMapView) return _filters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_filters);
}


/// Create a copy of ViewConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ViewConfigCopyWith<_ViewConfig> get copyWith => __$ViewConfigCopyWithImpl<_ViewConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ViewConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ViewConfig&&(identical(other.linkedSheetId, linkedSheetId) || other.linkedSheetId == linkedSheetId)&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.queryColumns, _queryColumns)&&const DeepCollectionEquality().equals(other.filters, _filters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,linkedSheetId,query,const DeepCollectionEquality().hash(_queryColumns),const DeepCollectionEquality().hash(_filters));
}

@override
String toString() {
    return 'ViewConfig(linkedSheetId: $linkedSheetId, query: $query, queryColumns: $queryColumns, filters: $filters)';
}


}

/// @nodoc
abstract mixin class _$ViewConfigCopyWith<$Res> implements $ViewConfigCopyWith<$Res> {
  factory _$ViewConfigCopyWith(_ViewConfig value, $Res Function(_ViewConfig) _then) = __$ViewConfigCopyWithImpl;
@override @useResult
$Res call({
 String? linkedSheetId, String query, List<String> queryColumns, Map<String, List<String>> filters
});




}
/// @nodoc
class __$ViewConfigCopyWithImpl<$Res>
    implements _$ViewConfigCopyWith<$Res> {
  __$ViewConfigCopyWithImpl(this._self, this._then);

  final _ViewConfig _self;
  final $Res Function(_ViewConfig) _then;

/// Create a copy of ViewConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? linkedSheetId = freezed,Object? query = null,Object? queryColumns = null,Object? filters = null,}) {
  return _then(_ViewConfig(
linkedSheetId: freezed == linkedSheetId ? _self.linkedSheetId : linkedSheetId // ignore: cast_nullable_to_non_nullable
as String?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,queryColumns: null == queryColumns ? _self._queryColumns : queryColumns // ignore: cast_nullable_to_non_nullable
as List<String>,filters: null == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>,
  ));
}


}

// dart format on
