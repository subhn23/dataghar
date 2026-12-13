// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workbook.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ParsedColumn {

 String get name; ColumnKind get kind;
/// Create a copy of ParsedColumn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedColumnCopyWith<ParsedColumn> get copyWith => _$ParsedColumnCopyWithImpl<ParsedColumn>(this as ParsedColumn, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParsedColumn;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedColumn&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind));
}


@override
int get hashCode {
  final _this = this as ParsedColumn;
  return Object.hash(runtimeType,_this.name,_this.kind);
}

@override
String toString() {
  final _this = this as ParsedColumn;
  return 'ParsedColumn(name: ${_this.name}, kind: ${_this.kind})';
}


}

/// @nodoc
abstract mixin class $ParsedColumnCopyWith<$Res>  {
  factory $ParsedColumnCopyWith(ParsedColumn value, $Res Function(ParsedColumn) _then) = _$ParsedColumnCopyWithImpl;
@useResult
$Res call({
 String name, ColumnKind kind
});




}
/// @nodoc
class _$ParsedColumnCopyWithImpl<$Res>
    implements $ParsedColumnCopyWith<$Res> {
  _$ParsedColumnCopyWithImpl(this._self, this._then);

  final ParsedColumn _self;
  final $Res Function(ParsedColumn) _then;

/// Create a copy of ParsedColumn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? kind = null,}) {
  return _then(ParsedColumn(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ColumnKind,
  ));
}

}


/// Adds pattern-matching-related methods to [ParsedColumn].
extension ParsedColumnPatterns on ParsedColumn {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParsedColumn value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParsedColumn() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParsedColumn value)  $default,){
final _that = this;
switch (_that) {
case _ParsedColumn():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParsedColumn value)?  $default,){
final _that = this;
switch (_that) {
case _ParsedColumn() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  ColumnKind kind)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParsedColumn() when $default != null:
return $default(_that.name,_that.kind);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  ColumnKind kind)  $default,) {final _that = this;
switch (_that) {
case _ParsedColumn():
return $default(_that.name,_that.kind);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  ColumnKind kind)?  $default,) {final _that = this;
switch (_that) {
case _ParsedColumn() when $default != null:
return $default(_that.name,_that.kind);case _:
  return null;

}
}

}

/// @nodoc


class _ParsedColumn implements ParsedColumn {
  const _ParsedColumn({required this.name, required this.kind});
  

@override final  String name;
@override final  ColumnKind kind;

/// Create a copy of ParsedColumn
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParsedColumnCopyWith<_ParsedColumn> get copyWith => __$ParsedColumnCopyWithImpl<_ParsedColumn>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParsedColumn&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,kind);
}

@override
String toString() {
    return 'ParsedColumn(name: $name, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$ParsedColumnCopyWith<$Res> implements $ParsedColumnCopyWith<$Res> {
  factory _$ParsedColumnCopyWith(_ParsedColumn value, $Res Function(_ParsedColumn) _then) = __$ParsedColumnCopyWithImpl;
@override @useResult
$Res call({
 String name, ColumnKind kind
});




}
/// @nodoc
class __$ParsedColumnCopyWithImpl<$Res>
    implements _$ParsedColumnCopyWith<$Res> {
  __$ParsedColumnCopyWithImpl(this._self, this._then);

  final _ParsedColumn _self;
  final $Res Function(_ParsedColumn) _then;

/// Create a copy of ParsedColumn
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? kind = null,}) {
  return _then(_ParsedColumn(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ColumnKind,
  ));
}


}

/// @nodoc
mixin _$ParsedSheet {

 String get name; List<ParsedColumn> get columns;/// One list per data row, as long as [columns]. Values are String, num,
/// bool or null; dates are ISO 8601 strings.
 List<List<Object?>> get rows; int? get keyColumn;
/// Create a copy of ParsedSheet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedSheetCopyWith<ParsedSheet> get copyWith => _$ParsedSheetCopyWithImpl<ParsedSheet>(this as ParsedSheet, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParsedSheet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedSheet&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.columns, _this.columns)&&const DeepCollectionEquality().equals(other.rows, _this.rows)&&(identical(other.keyColumn, _this.keyColumn) || other.keyColumn == _this.keyColumn));
}


@override
int get hashCode {
  final _this = this as ParsedSheet;
  return Object.hash(runtimeType,_this.name,const DeepCollectionEquality().hash(_this.columns),const DeepCollectionEquality().hash(_this.rows),_this.keyColumn);
}

@override
String toString() {
  final _this = this as ParsedSheet;
  return 'ParsedSheet(name: ${_this.name}, columns: ${_this.columns}, rows: ${_this.rows}, keyColumn: ${_this.keyColumn})';
}


}

/// @nodoc
abstract mixin class $ParsedSheetCopyWith<$Res>  {
  factory $ParsedSheetCopyWith(ParsedSheet value, $Res Function(ParsedSheet) _then) = _$ParsedSheetCopyWithImpl;
@useResult
$Res call({
 String name, List<ParsedColumn> columns, List<List<Object?>> rows, int? keyColumn
});




}
/// @nodoc
class _$ParsedSheetCopyWithImpl<$Res>
    implements $ParsedSheetCopyWith<$Res> {
  _$ParsedSheetCopyWithImpl(this._self, this._then);

  final ParsedSheet _self;
  final $Res Function(ParsedSheet) _then;

/// Create a copy of ParsedSheet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? columns = null,Object? rows = null,Object? keyColumn = freezed,}) {
  return _then(ParsedSheet(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,columns: null == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as List<ParsedColumn>,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<List<Object?>>,keyColumn: freezed == keyColumn ? _self.keyColumn : keyColumn // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ParsedSheet].
extension ParsedSheetPatterns on ParsedSheet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParsedSheet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParsedSheet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParsedSheet value)  $default,){
final _that = this;
switch (_that) {
case _ParsedSheet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParsedSheet value)?  $default,){
final _that = this;
switch (_that) {
case _ParsedSheet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  List<ParsedColumn> columns,  List<List<Object?>> rows,  int? keyColumn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParsedSheet() when $default != null:
return $default(_that.name,_that.columns,_that.rows,_that.keyColumn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  List<ParsedColumn> columns,  List<List<Object?>> rows,  int? keyColumn)  $default,) {final _that = this;
switch (_that) {
case _ParsedSheet():
return $default(_that.name,_that.columns,_that.rows,_that.keyColumn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  List<ParsedColumn> columns,  List<List<Object?>> rows,  int? keyColumn)?  $default,) {final _that = this;
switch (_that) {
case _ParsedSheet() when $default != null:
return $default(_that.name,_that.columns,_that.rows,_that.keyColumn);case _:
  return null;

}
}

}

/// @nodoc


class _ParsedSheet implements ParsedSheet {
  const _ParsedSheet({required this.name, required  List<ParsedColumn> columns, required  List<List<Object?>> rows, this.keyColumn}): _columns = columns,_rows = rows;
  

@override final  String name;
 final  List<ParsedColumn> _columns;
@override List<ParsedColumn> get columns {
  if (_columns is EqualUnmodifiableListView) return _columns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_columns);
}

/// One list per data row, as long as [columns]. Values are String, num,
/// bool or null; dates are ISO 8601 strings.
 final  List<List<Object?>> _rows;
/// One list per data row, as long as [columns]. Values are String, num,
/// bool or null; dates are ISO 8601 strings.
@override List<List<Object?>> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

@override final  int? keyColumn;

/// Create a copy of ParsedSheet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParsedSheetCopyWith<_ParsedSheet> get copyWith => __$ParsedSheetCopyWithImpl<_ParsedSheet>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParsedSheet&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.columns, _columns)&&const DeepCollectionEquality().equals(other.rows, _rows)&&(identical(other.keyColumn, keyColumn) || other.keyColumn == keyColumn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_columns),const DeepCollectionEquality().hash(_rows),keyColumn);
}

@override
String toString() {
    return 'ParsedSheet(name: $name, columns: $columns, rows: $rows, keyColumn: $keyColumn)';
}


}

/// @nodoc
abstract mixin class _$ParsedSheetCopyWith<$Res> implements $ParsedSheetCopyWith<$Res> {
  factory _$ParsedSheetCopyWith(_ParsedSheet value, $Res Function(_ParsedSheet) _then) = __$ParsedSheetCopyWithImpl;
@override @useResult
$Res call({
 String name, List<ParsedColumn> columns, List<List<Object?>> rows, int? keyColumn
});




}
/// @nodoc
class __$ParsedSheetCopyWithImpl<$Res>
    implements _$ParsedSheetCopyWith<$Res> {
  __$ParsedSheetCopyWithImpl(this._self, this._then);

  final _ParsedSheet _self;
  final $Res Function(_ParsedSheet) _then;

/// Create a copy of ParsedSheet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? columns = null,Object? rows = null,Object? keyColumn = freezed,}) {
  return _then(_ParsedSheet(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,columns: null == columns ? _self._columns : columns // ignore: cast_nullable_to_non_nullable
as List<ParsedColumn>,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<List<Object?>>,keyColumn: freezed == keyColumn ? _self.keyColumn : keyColumn // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$ParsedWorkbook {

 String get fileName; List<ParsedSheet> get sheets;
/// Create a copy of ParsedWorkbook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedWorkbookCopyWith<ParsedWorkbook> get copyWith => _$ParsedWorkbookCopyWithImpl<ParsedWorkbook>(this as ParsedWorkbook, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParsedWorkbook;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedWorkbook&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&const DeepCollectionEquality().equals(other.sheets, _this.sheets));
}


@override
int get hashCode {
  final _this = this as ParsedWorkbook;
  return Object.hash(runtimeType,_this.fileName,const DeepCollectionEquality().hash(_this.sheets));
}

@override
String toString() {
  final _this = this as ParsedWorkbook;
  return 'ParsedWorkbook(fileName: ${_this.fileName}, sheets: ${_this.sheets})';
}


}

/// @nodoc
abstract mixin class $ParsedWorkbookCopyWith<$Res>  {
  factory $ParsedWorkbookCopyWith(ParsedWorkbook value, $Res Function(ParsedWorkbook) _then) = _$ParsedWorkbookCopyWithImpl;
@useResult
$Res call({
 String fileName, List<ParsedSheet> sheets
});




}
/// @nodoc
class _$ParsedWorkbookCopyWithImpl<$Res>
    implements $ParsedWorkbookCopyWith<$Res> {
  _$ParsedWorkbookCopyWithImpl(this._self, this._then);

  final ParsedWorkbook _self;
  final $Res Function(ParsedWorkbook) _then;

/// Create a copy of ParsedWorkbook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileName = null,Object? sheets = null,}) {
  return _then(ParsedWorkbook(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,sheets: null == sheets ? _self.sheets : sheets // ignore: cast_nullable_to_non_nullable
as List<ParsedSheet>,
  ));
}

}


/// Adds pattern-matching-related methods to [ParsedWorkbook].
extension ParsedWorkbookPatterns on ParsedWorkbook {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParsedWorkbook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParsedWorkbook() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParsedWorkbook value)  $default,){
final _that = this;
switch (_that) {
case _ParsedWorkbook():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParsedWorkbook value)?  $default,){
final _that = this;
switch (_that) {
case _ParsedWorkbook() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fileName,  List<ParsedSheet> sheets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParsedWorkbook() when $default != null:
return $default(_that.fileName,_that.sheets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fileName,  List<ParsedSheet> sheets)  $default,) {final _that = this;
switch (_that) {
case _ParsedWorkbook():
return $default(_that.fileName,_that.sheets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fileName,  List<ParsedSheet> sheets)?  $default,) {final _that = this;
switch (_that) {
case _ParsedWorkbook() when $default != null:
return $default(_that.fileName,_that.sheets);case _:
  return null;

}
}

}

/// @nodoc


class _ParsedWorkbook implements ParsedWorkbook {
  const _ParsedWorkbook({required this.fileName, required  List<ParsedSheet> sheets}): _sheets = sheets;
  

@override final  String fileName;
 final  List<ParsedSheet> _sheets;
@override List<ParsedSheet> get sheets {
  if (_sheets is EqualUnmodifiableListView) return _sheets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sheets);
}


/// Create a copy of ParsedWorkbook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParsedWorkbookCopyWith<_ParsedWorkbook> get copyWith => __$ParsedWorkbookCopyWithImpl<_ParsedWorkbook>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParsedWorkbook&&(identical(other.fileName, fileName) || other.fileName == fileName)&&const DeepCollectionEquality().equals(other.sheets, _sheets));
}


@override
int get hashCode {
    return Object.hash(runtimeType,fileName,const DeepCollectionEquality().hash(_sheets));
}

@override
String toString() {
    return 'ParsedWorkbook(fileName: $fileName, sheets: $sheets)';
}


}

/// @nodoc
abstract mixin class _$ParsedWorkbookCopyWith<$Res> implements $ParsedWorkbookCopyWith<$Res> {
  factory _$ParsedWorkbookCopyWith(_ParsedWorkbook value, $Res Function(_ParsedWorkbook) _then) = __$ParsedWorkbookCopyWithImpl;
@override @useResult
$Res call({
 String fileName, List<ParsedSheet> sheets
});




}
/// @nodoc
class __$ParsedWorkbookCopyWithImpl<$Res>
    implements _$ParsedWorkbookCopyWith<$Res> {
  __$ParsedWorkbookCopyWithImpl(this._self, this._then);

  final _ParsedWorkbook _self;
  final $Res Function(_ParsedWorkbook) _then;

/// Create a copy of ParsedWorkbook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileName = null,Object? sheets = null,}) {
  return _then(_ParsedWorkbook(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,sheets: null == sheets ? _self._sheets : sheets // ignore: cast_nullable_to_non_nullable
as List<ParsedSheet>,
  ));
}


}

// dart format on
