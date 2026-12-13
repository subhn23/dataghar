// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SearchState {

 ViewConfig get config; List<ViewColumn> get columns; List<ResultRow> get rows; int get matched; int get total; int get offset;/// Other sheets that have a key column, if this one has one too.
 List<Sheet> get linkable; List<SavedView> get views;
/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchStateCopyWith<SearchState> get copyWith => _$SearchStateCopyWithImpl<SearchState>(this as SearchState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SearchState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchState&&(identical(other.config, _this.config) || other.config == _this.config)&&const DeepCollectionEquality().equals(other.columns, _this.columns)&&const DeepCollectionEquality().equals(other.rows, _this.rows)&&(identical(other.matched, _this.matched) || other.matched == _this.matched)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.offset, _this.offset) || other.offset == _this.offset)&&const DeepCollectionEquality().equals(other.linkable, _this.linkable)&&const DeepCollectionEquality().equals(other.views, _this.views));
}


@override
int get hashCode {
  final _this = this as SearchState;
  return Object.hash(runtimeType,_this.config,const DeepCollectionEquality().hash(_this.columns),const DeepCollectionEquality().hash(_this.rows),_this.matched,_this.total,_this.offset,const DeepCollectionEquality().hash(_this.linkable),const DeepCollectionEquality().hash(_this.views));
}

@override
String toString() {
  final _this = this as SearchState;
  return 'SearchState(config: ${_this.config}, columns: ${_this.columns}, rows: ${_this.rows}, matched: ${_this.matched}, total: ${_this.total}, offset: ${_this.offset}, linkable: ${_this.linkable}, views: ${_this.views})';
}


}

/// @nodoc
abstract mixin class $SearchStateCopyWith<$Res>  {
  factory $SearchStateCopyWith(SearchState value, $Res Function(SearchState) _then) = _$SearchStateCopyWithImpl;
@useResult
$Res call({
 ViewConfig config, List<ViewColumn> columns, List<ResultRow> rows, int matched, int total, int offset, List<Sheet> linkable, List<SavedView> views
});


$ViewConfigCopyWith<$Res> get config;

}
/// @nodoc
class _$SearchStateCopyWithImpl<$Res>
    implements $SearchStateCopyWith<$Res> {
  _$SearchStateCopyWithImpl(this._self, this._then);

  final SearchState _self;
  final $Res Function(SearchState) _then;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? config = null,Object? columns = null,Object? rows = null,Object? matched = null,Object? total = null,Object? offset = null,Object? linkable = null,Object? views = null,}) {
  return _then(SearchState(
config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as ViewConfig,columns: null == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as List<ViewColumn>,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<ResultRow>,matched: null == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,linkable: null == linkable ? _self.linkable : linkable // ignore: cast_nullable_to_non_nullable
as List<Sheet>,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as List<SavedView>,
  ));
}
/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ViewConfigCopyWith<$Res> get config {
  
  return $ViewConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}


/// Adds pattern-matching-related methods to [SearchState].
extension SearchStatePatterns on SearchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchState value)  $default,){
final _that = this;
switch (_that) {
case _SearchState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchState value)?  $default,){
final _that = this;
switch (_that) {
case _SearchState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ViewConfig config,  List<ViewColumn> columns,  List<ResultRow> rows,  int matched,  int total,  int offset,  List<Sheet> linkable,  List<SavedView> views)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchState() when $default != null:
return $default(_that.config,_that.columns,_that.rows,_that.matched,_that.total,_that.offset,_that.linkable,_that.views);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ViewConfig config,  List<ViewColumn> columns,  List<ResultRow> rows,  int matched,  int total,  int offset,  List<Sheet> linkable,  List<SavedView> views)  $default,) {final _that = this;
switch (_that) {
case _SearchState():
return $default(_that.config,_that.columns,_that.rows,_that.matched,_that.total,_that.offset,_that.linkable,_that.views);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ViewConfig config,  List<ViewColumn> columns,  List<ResultRow> rows,  int matched,  int total,  int offset,  List<Sheet> linkable,  List<SavedView> views)?  $default,) {final _that = this;
switch (_that) {
case _SearchState() when $default != null:
return $default(_that.config,_that.columns,_that.rows,_that.matched,_that.total,_that.offset,_that.linkable,_that.views);case _:
  return null;

}
}

}

/// @nodoc


class _SearchState implements SearchState {
  const _SearchState({required this.config, required  List<ViewColumn> columns, required  List<ResultRow> rows, required this.matched, required this.total, required this.offset, required  List<Sheet> linkable, required  List<SavedView> views}): _columns = columns,_rows = rows,_linkable = linkable,_views = views;
  

@override final  ViewConfig config;
 final  List<ViewColumn> _columns;
@override List<ViewColumn> get columns {
  if (_columns is EqualUnmodifiableListView) return _columns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_columns);
}

 final  List<ResultRow> _rows;
@override List<ResultRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

@override final  int matched;
@override final  int total;
@override final  int offset;
/// Other sheets that have a key column, if this one has one too.
 final  List<Sheet> _linkable;
/// Other sheets that have a key column, if this one has one too.
@override List<Sheet> get linkable {
  if (_linkable is EqualUnmodifiableListView) return _linkable;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_linkable);
}

 final  List<SavedView> _views;
@override List<SavedView> get views {
  if (_views is EqualUnmodifiableListView) return _views;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_views);
}


/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchStateCopyWith<_SearchState> get copyWith => __$SearchStateCopyWithImpl<_SearchState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchState&&(identical(other.config, config) || other.config == config)&&const DeepCollectionEquality().equals(other.columns, _columns)&&const DeepCollectionEquality().equals(other.rows, _rows)&&(identical(other.matched, matched) || other.matched == matched)&&(identical(other.total, total) || other.total == total)&&(identical(other.offset, offset) || other.offset == offset)&&const DeepCollectionEquality().equals(other.linkable, _linkable)&&const DeepCollectionEquality().equals(other.views, _views));
}


@override
int get hashCode {
    return Object.hash(runtimeType,config,const DeepCollectionEquality().hash(_columns),const DeepCollectionEquality().hash(_rows),matched,total,offset,const DeepCollectionEquality().hash(_linkable),const DeepCollectionEquality().hash(_views));
}

@override
String toString() {
    return 'SearchState(config: $config, columns: $columns, rows: $rows, matched: $matched, total: $total, offset: $offset, linkable: $linkable, views: $views)';
}


}

/// @nodoc
abstract mixin class _$SearchStateCopyWith<$Res> implements $SearchStateCopyWith<$Res> {
  factory _$SearchStateCopyWith(_SearchState value, $Res Function(_SearchState) _then) = __$SearchStateCopyWithImpl;
@override @useResult
$Res call({
 ViewConfig config, List<ViewColumn> columns, List<ResultRow> rows, int matched, int total, int offset, List<Sheet> linkable, List<SavedView> views
});


@override $ViewConfigCopyWith<$Res> get config;

}
/// @nodoc
class __$SearchStateCopyWithImpl<$Res>
    implements _$SearchStateCopyWith<$Res> {
  __$SearchStateCopyWithImpl(this._self, this._then);

  final _SearchState _self;
  final $Res Function(_SearchState) _then;

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? config = null,Object? columns = null,Object? rows = null,Object? matched = null,Object? total = null,Object? offset = null,Object? linkable = null,Object? views = null,}) {
  return _then(_SearchState(
config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as ViewConfig,columns: null == columns ? _self._columns : columns // ignore: cast_nullable_to_non_nullable
as List<ViewColumn>,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<ResultRow>,matched: null == matched ? _self.matched : matched // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,linkable: null == linkable ? _self._linkable : linkable // ignore: cast_nullable_to_non_nullable
as List<Sheet>,views: null == views ? _self._views : views // ignore: cast_nullable_to_non_nullable
as List<SavedView>,
  ));
}

/// Create a copy of SearchState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ViewConfigCopyWith<$Res> get config {
  
  return $ViewConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}

// dart format on
