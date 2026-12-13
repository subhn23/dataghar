// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImportEvent implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportEvent'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportEvent()';
}


}

/// @nodoc
class $ImportEventCopyWith<$Res>  {
$ImportEventCopyWith(ImportEvent _, $Res Function(ImportEvent) __);
}


/// Adds pattern-matching-related methods to [ImportEvent].
extension ImportEventPatterns on ImportEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FilePicked value)?  filePicked,TResult Function( KindChanged value)?  kindChanged,TResult Function( KeyChanged value)?  keyChanged,TResult Function( Confirmed value)?  confirmed,TResult Function( ConflictsChosen value)?  conflictsChosen,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FilePicked() when filePicked != null:
return filePicked(_that);case KindChanged() when kindChanged != null:
return kindChanged(_that);case KeyChanged() when keyChanged != null:
return keyChanged(_that);case Confirmed() when confirmed != null:
return confirmed(_that);case ConflictsChosen() when conflictsChosen != null:
return conflictsChosen(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FilePicked value)  filePicked,required TResult Function( KindChanged value)  kindChanged,required TResult Function( KeyChanged value)  keyChanged,required TResult Function( Confirmed value)  confirmed,required TResult Function( ConflictsChosen value)  conflictsChosen,}){
final _that = this;
switch (_that) {
case FilePicked():
return filePicked(_that);case KindChanged():
return kindChanged(_that);case KeyChanged():
return keyChanged(_that);case Confirmed():
return confirmed(_that);case ConflictsChosen():
return conflictsChosen(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FilePicked value)?  filePicked,TResult? Function( KindChanged value)?  kindChanged,TResult? Function( KeyChanged value)?  keyChanged,TResult? Function( Confirmed value)?  confirmed,TResult? Function( ConflictsChosen value)?  conflictsChosen,}){
final _that = this;
switch (_that) {
case FilePicked() when filePicked != null:
return filePicked(_that);case KindChanged() when kindChanged != null:
return kindChanged(_that);case KeyChanged() when keyChanged != null:
return keyChanged(_that);case Confirmed() when confirmed != null:
return confirmed(_that);case ConflictsChosen() when conflictsChosen != null:
return conflictsChosen(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String name,  Uint8List bytes)?  filePicked,TResult Function( int sheet,  int column,  ColumnKind kind)?  kindChanged,TResult Function( int sheet,  int? column)?  keyChanged,TResult Function()?  confirmed,TResult Function( Set<String> ids,  bool useFile)?  conflictsChosen,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FilePicked() when filePicked != null:
return filePicked(_that.name,_that.bytes);case KindChanged() when kindChanged != null:
return kindChanged(_that.sheet,_that.column,_that.kind);case KeyChanged() when keyChanged != null:
return keyChanged(_that.sheet,_that.column);case Confirmed() when confirmed != null:
return confirmed();case ConflictsChosen() when conflictsChosen != null:
return conflictsChosen(_that.ids,_that.useFile);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String name,  Uint8List bytes)  filePicked,required TResult Function( int sheet,  int column,  ColumnKind kind)  kindChanged,required TResult Function( int sheet,  int? column)  keyChanged,required TResult Function()  confirmed,required TResult Function( Set<String> ids,  bool useFile)  conflictsChosen,}) {final _that = this;
switch (_that) {
case FilePicked():
return filePicked(_that.name,_that.bytes);case KindChanged():
return kindChanged(_that.sheet,_that.column,_that.kind);case KeyChanged():
return keyChanged(_that.sheet,_that.column);case Confirmed():
return confirmed();case ConflictsChosen():
return conflictsChosen(_that.ids,_that.useFile);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String name,  Uint8List bytes)?  filePicked,TResult? Function( int sheet,  int column,  ColumnKind kind)?  kindChanged,TResult? Function( int sheet,  int? column)?  keyChanged,TResult? Function()?  confirmed,TResult? Function( Set<String> ids,  bool useFile)?  conflictsChosen,}) {final _that = this;
switch (_that) {
case FilePicked() when filePicked != null:
return filePicked(_that.name,_that.bytes);case KindChanged() when kindChanged != null:
return kindChanged(_that.sheet,_that.column,_that.kind);case KeyChanged() when keyChanged != null:
return keyChanged(_that.sheet,_that.column);case Confirmed() when confirmed != null:
return confirmed();case ConflictsChosen() when conflictsChosen != null:
return conflictsChosen(_that.ids,_that.useFile);case _:
  return null;

}
}

}

/// @nodoc


class FilePicked with DiagnosticableTreeMixin implements ImportEvent {
  const FilePicked(this.name, this.bytes);
  

 final  String name;
 final  Uint8List bytes;

/// Create a copy of ImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilePickedCopyWith<FilePicked> get copyWith => _$FilePickedCopyWithImpl<FilePicked>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportEvent.filePicked'))
    ..add(DiagnosticsProperty('name', name))..add(DiagnosticsProperty('bytes', bytes));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FilePicked&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.bytes, bytes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,const DeepCollectionEquality().hash(bytes));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportEvent.filePicked(name: $name, bytes: $bytes)';
}


}

/// @nodoc
abstract mixin class $FilePickedCopyWith<$Res> implements $ImportEventCopyWith<$Res> {
  factory $FilePickedCopyWith(FilePicked value, $Res Function(FilePicked) _then) = _$FilePickedCopyWithImpl;
@useResult
$Res call({
 String name, Uint8List bytes
});




}
/// @nodoc
class _$FilePickedCopyWithImpl<$Res>
    implements $FilePickedCopyWith<$Res> {
  _$FilePickedCopyWithImpl(this._self, this._then);

  final FilePicked _self;
  final $Res Function(FilePicked) _then;

/// Create a copy of ImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? bytes = null,}) {
  return _then(FilePicked(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,
  ));
}


}

/// @nodoc


class KindChanged with DiagnosticableTreeMixin implements ImportEvent {
  const KindChanged(this.sheet, this.column, this.kind);
  

 final  int sheet;
 final  int column;
 final  ColumnKind kind;

/// Create a copy of ImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KindChangedCopyWith<KindChanged> get copyWith => _$KindChangedCopyWithImpl<KindChanged>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportEvent.kindChanged'))
    ..add(DiagnosticsProperty('sheet', sheet))..add(DiagnosticsProperty('column', column))..add(DiagnosticsProperty('kind', kind));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KindChanged&&(identical(other.sheet, sheet) || other.sheet == sheet)&&(identical(other.column, column) || other.column == column)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sheet,column,kind);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportEvent.kindChanged(sheet: $sheet, column: $column, kind: $kind)';
}


}

/// @nodoc
abstract mixin class $KindChangedCopyWith<$Res> implements $ImportEventCopyWith<$Res> {
  factory $KindChangedCopyWith(KindChanged value, $Res Function(KindChanged) _then) = _$KindChangedCopyWithImpl;
@useResult
$Res call({
 int sheet, int column, ColumnKind kind
});




}
/// @nodoc
class _$KindChangedCopyWithImpl<$Res>
    implements $KindChangedCopyWith<$Res> {
  _$KindChangedCopyWithImpl(this._self, this._then);

  final KindChanged _self;
  final $Res Function(KindChanged) _then;

/// Create a copy of ImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sheet = null,Object? column = null,Object? kind = null,}) {
  return _then(KindChanged(
null == sheet ? _self.sheet : sheet // ignore: cast_nullable_to_non_nullable
as int,null == column ? _self.column : column // ignore: cast_nullable_to_non_nullable
as int,null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ColumnKind,
  ));
}


}

/// @nodoc


class KeyChanged with DiagnosticableTreeMixin implements ImportEvent {
  const KeyChanged(this.sheet, this.column);
  

 final  int sheet;
 final  int? column;

/// Create a copy of ImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$KeyChangedCopyWith<KeyChanged> get copyWith => _$KeyChangedCopyWithImpl<KeyChanged>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportEvent.keyChanged'))
    ..add(DiagnosticsProperty('sheet', sheet))..add(DiagnosticsProperty('column', column));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is KeyChanged&&(identical(other.sheet, sheet) || other.sheet == sheet)&&(identical(other.column, column) || other.column == column));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sheet,column);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportEvent.keyChanged(sheet: $sheet, column: $column)';
}


}

/// @nodoc
abstract mixin class $KeyChangedCopyWith<$Res> implements $ImportEventCopyWith<$Res> {
  factory $KeyChangedCopyWith(KeyChanged value, $Res Function(KeyChanged) _then) = _$KeyChangedCopyWithImpl;
@useResult
$Res call({
 int sheet, int? column
});




}
/// @nodoc
class _$KeyChangedCopyWithImpl<$Res>
    implements $KeyChangedCopyWith<$Res> {
  _$KeyChangedCopyWithImpl(this._self, this._then);

  final KeyChanged _self;
  final $Res Function(KeyChanged) _then;

/// Create a copy of ImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sheet = null,Object? column = freezed,}) {
  return _then(KeyChanged(
null == sheet ? _self.sheet : sheet // ignore: cast_nullable_to_non_nullable
as int,freezed == column ? _self.column : column // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class Confirmed with DiagnosticableTreeMixin implements ImportEvent {
  const Confirmed();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportEvent.confirmed'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Confirmed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportEvent.confirmed()';
}


}




/// @nodoc


class ConflictsChosen with DiagnosticableTreeMixin implements ImportEvent {
  const ConflictsChosen( Set<String> ids, {required this.useFile}): _ids = ids;
  

 final  Set<String> _ids;
 Set<String> get ids {
  if (_ids is EqualUnmodifiableSetView) return _ids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_ids);
}

 final  bool useFile;

/// Create a copy of ImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConflictsChosenCopyWith<ConflictsChosen> get copyWith => _$ConflictsChosenCopyWithImpl<ConflictsChosen>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportEvent.conflictsChosen'))
    ..add(DiagnosticsProperty('ids', ids))..add(DiagnosticsProperty('useFile', useFile));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConflictsChosen&&const DeepCollectionEquality().equals(other.ids, _ids)&&(identical(other.useFile, useFile) || other.useFile == useFile));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_ids),useFile);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportEvent.conflictsChosen(ids: $ids, useFile: $useFile)';
}


}

/// @nodoc
abstract mixin class $ConflictsChosenCopyWith<$Res> implements $ImportEventCopyWith<$Res> {
  factory $ConflictsChosenCopyWith(ConflictsChosen value, $Res Function(ConflictsChosen) _then) = _$ConflictsChosenCopyWithImpl;
@useResult
$Res call({
 Set<String> ids, bool useFile
});




}
/// @nodoc
class _$ConflictsChosenCopyWithImpl<$Res>
    implements $ConflictsChosenCopyWith<$Res> {
  _$ConflictsChosenCopyWithImpl(this._self, this._then);

  final ConflictsChosen _self;
  final $Res Function(ConflictsChosen) _then;

/// Create a copy of ImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ids = null,Object? useFile = null,}) {
  return _then(ConflictsChosen(
null == ids ? _self._ids : ids // ignore: cast_nullable_to_non_nullable
as Set<String>,useFile: null == useFile ? _self.useFile : useFile // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ImportState implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportState'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportState()';
}


}

/// @nodoc
class $ImportStateCopyWith<$Res>  {
$ImportStateCopyWith(ImportState _, $Res Function(ImportState) __);
}


/// Adds pattern-matching-related methods to [ImportState].
extension ImportStatePatterns on ImportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ImportWorking value)?  working,TResult Function( ImportReview value)?  review,TResult Function( ImportConflicts value)?  conflicts,TResult Function( ImportDone value)?  done,TResult Function( ImportFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ImportWorking() when working != null:
return working(_that);case ImportReview() when review != null:
return review(_that);case ImportConflicts() when conflicts != null:
return conflicts(_that);case ImportDone() when done != null:
return done(_that);case ImportFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ImportWorking value)  working,required TResult Function( ImportReview value)  review,required TResult Function( ImportConflicts value)  conflicts,required TResult Function( ImportDone value)  done,required TResult Function( ImportFailure value)  failure,}){
final _that = this;
switch (_that) {
case ImportWorking():
return working(_that);case ImportReview():
return review(_that);case ImportConflicts():
return conflicts(_that);case ImportDone():
return done(_that);case ImportFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ImportWorking value)?  working,TResult? Function( ImportReview value)?  review,TResult? Function( ImportConflicts value)?  conflicts,TResult? Function( ImportDone value)?  done,TResult? Function( ImportFailure value)?  failure,}){
final _that = this;
switch (_that) {
case ImportWorking() when working != null:
return working(_that);case ImportReview() when review != null:
return review(_that);case ImportConflicts() when conflicts != null:
return conflicts(_that);case ImportDone() when done != null:
return done(_that);case ImportFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String message)?  working,TResult Function( ParsedWorkbook workbook)?  review,TResult Function( ParsedWorkbook workbook,  List<Conflict> conflicts,  Set<String> useFile)?  conflicts,TResult Function( String message)?  done,TResult Function( String message)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ImportWorking() when working != null:
return working(_that.message);case ImportReview() when review != null:
return review(_that.workbook);case ImportConflicts() when conflicts != null:
return conflicts(_that.workbook,_that.conflicts,_that.useFile);case ImportDone() when done != null:
return done(_that.message);case ImportFailure() when failure != null:
return failure(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String message)  working,required TResult Function( ParsedWorkbook workbook)  review,required TResult Function( ParsedWorkbook workbook,  List<Conflict> conflicts,  Set<String> useFile)  conflicts,required TResult Function( String message)  done,required TResult Function( String message)  failure,}) {final _that = this;
switch (_that) {
case ImportWorking():
return working(_that.message);case ImportReview():
return review(_that.workbook);case ImportConflicts():
return conflicts(_that.workbook,_that.conflicts,_that.useFile);case ImportDone():
return done(_that.message);case ImportFailure():
return failure(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String message)?  working,TResult? Function( ParsedWorkbook workbook)?  review,TResult? Function( ParsedWorkbook workbook,  List<Conflict> conflicts,  Set<String> useFile)?  conflicts,TResult? Function( String message)?  done,TResult? Function( String message)?  failure,}) {final _that = this;
switch (_that) {
case ImportWorking() when working != null:
return working(_that.message);case ImportReview() when review != null:
return review(_that.workbook);case ImportConflicts() when conflicts != null:
return conflicts(_that.workbook,_that.conflicts,_that.useFile);case ImportDone() when done != null:
return done(_that.message);case ImportFailure() when failure != null:
return failure(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class ImportWorking with DiagnosticableTreeMixin implements ImportState {
  const ImportWorking(this.message);
  

 final  String message;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportWorkingCopyWith<ImportWorking> get copyWith => _$ImportWorkingCopyWithImpl<ImportWorking>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportState.working'))
    ..add(DiagnosticsProperty('message', message));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportWorking&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportState.working(message: $message)';
}


}

/// @nodoc
abstract mixin class $ImportWorkingCopyWith<$Res> implements $ImportStateCopyWith<$Res> {
  factory $ImportWorkingCopyWith(ImportWorking value, $Res Function(ImportWorking) _then) = _$ImportWorkingCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ImportWorkingCopyWithImpl<$Res>
    implements $ImportWorkingCopyWith<$Res> {
  _$ImportWorkingCopyWithImpl(this._self, this._then);

  final ImportWorking _self;
  final $Res Function(ImportWorking) _then;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ImportWorking(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ImportReview with DiagnosticableTreeMixin implements ImportState {
  const ImportReview(this.workbook);
  

 final  ParsedWorkbook workbook;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportReviewCopyWith<ImportReview> get copyWith => _$ImportReviewCopyWithImpl<ImportReview>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportState.review'))
    ..add(DiagnosticsProperty('workbook', workbook));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportReview&&(identical(other.workbook, workbook) || other.workbook == workbook));
}


@override
int get hashCode {
    return Object.hash(runtimeType,workbook);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportState.review(workbook: $workbook)';
}


}

/// @nodoc
abstract mixin class $ImportReviewCopyWith<$Res> implements $ImportStateCopyWith<$Res> {
  factory $ImportReviewCopyWith(ImportReview value, $Res Function(ImportReview) _then) = _$ImportReviewCopyWithImpl;
@useResult
$Res call({
 ParsedWorkbook workbook
});


$ParsedWorkbookCopyWith<$Res> get workbook;

}
/// @nodoc
class _$ImportReviewCopyWithImpl<$Res>
    implements $ImportReviewCopyWith<$Res> {
  _$ImportReviewCopyWithImpl(this._self, this._then);

  final ImportReview _self;
  final $Res Function(ImportReview) _then;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? workbook = null,}) {
  return _then(ImportReview(
null == workbook ? _self.workbook : workbook // ignore: cast_nullable_to_non_nullable
as ParsedWorkbook,
  ));
}

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParsedWorkbookCopyWith<$Res> get workbook {
  
  return $ParsedWorkbookCopyWith<$Res>(_self.workbook, (value) {
    return _then(_self.copyWith(workbook: value));
  });
}
}

/// @nodoc


class ImportConflicts with DiagnosticableTreeMixin implements ImportState {
  const ImportConflicts(this.workbook,  List<Conflict> conflicts,  Set<String> useFile): _conflicts = conflicts,_useFile = useFile;
  

 final  ParsedWorkbook workbook;
 final  List<Conflict> _conflicts;
 List<Conflict> get conflicts {
  if (_conflicts is EqualUnmodifiableListView) return _conflicts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conflicts);
}

 final  Set<String> _useFile;
 Set<String> get useFile {
  if (_useFile is EqualUnmodifiableSetView) return _useFile;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_useFile);
}


/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportConflictsCopyWith<ImportConflicts> get copyWith => _$ImportConflictsCopyWithImpl<ImportConflicts>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportState.conflicts'))
    ..add(DiagnosticsProperty('workbook', workbook))..add(DiagnosticsProperty('conflicts', conflicts))..add(DiagnosticsProperty('useFile', useFile));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportConflicts&&(identical(other.workbook, workbook) || other.workbook == workbook)&&const DeepCollectionEquality().equals(other.conflicts, _conflicts)&&const DeepCollectionEquality().equals(other.useFile, _useFile));
}


@override
int get hashCode {
    return Object.hash(runtimeType,workbook,const DeepCollectionEquality().hash(_conflicts),const DeepCollectionEquality().hash(_useFile));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportState.conflicts(workbook: $workbook, conflicts: $conflicts, useFile: $useFile)';
}


}

/// @nodoc
abstract mixin class $ImportConflictsCopyWith<$Res> implements $ImportStateCopyWith<$Res> {
  factory $ImportConflictsCopyWith(ImportConflicts value, $Res Function(ImportConflicts) _then) = _$ImportConflictsCopyWithImpl;
@useResult
$Res call({
 ParsedWorkbook workbook, List<Conflict> conflicts, Set<String> useFile
});


$ParsedWorkbookCopyWith<$Res> get workbook;

}
/// @nodoc
class _$ImportConflictsCopyWithImpl<$Res>
    implements $ImportConflictsCopyWith<$Res> {
  _$ImportConflictsCopyWithImpl(this._self, this._then);

  final ImportConflicts _self;
  final $Res Function(ImportConflicts) _then;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? workbook = null,Object? conflicts = null,Object? useFile = null,}) {
  return _then(ImportConflicts(
null == workbook ? _self.workbook : workbook // ignore: cast_nullable_to_non_nullable
as ParsedWorkbook,null == conflicts ? _self._conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<Conflict>,null == useFile ? _self._useFile : useFile // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ParsedWorkbookCopyWith<$Res> get workbook {
  
  return $ParsedWorkbookCopyWith<$Res>(_self.workbook, (value) {
    return _then(_self.copyWith(workbook: value));
  });
}
}

/// @nodoc


class ImportDone with DiagnosticableTreeMixin implements ImportState {
  const ImportDone(this.message);
  

 final  String message;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportDoneCopyWith<ImportDone> get copyWith => _$ImportDoneCopyWithImpl<ImportDone>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportState.done'))
    ..add(DiagnosticsProperty('message', message));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportDone&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportState.done(message: $message)';
}


}

/// @nodoc
abstract mixin class $ImportDoneCopyWith<$Res> implements $ImportStateCopyWith<$Res> {
  factory $ImportDoneCopyWith(ImportDone value, $Res Function(ImportDone) _then) = _$ImportDoneCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ImportDoneCopyWithImpl<$Res>
    implements $ImportDoneCopyWith<$Res> {
  _$ImportDoneCopyWithImpl(this._self, this._then);

  final ImportDone _self;
  final $Res Function(ImportDone) _then;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ImportDone(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ImportFailure with DiagnosticableTreeMixin implements ImportState {
  const ImportFailure(this.message);
  

 final  String message;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportFailureCopyWith<ImportFailure> get copyWith => _$ImportFailureCopyWithImpl<ImportFailure>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'ImportState.failure'))
    ..add(DiagnosticsProperty('message', message));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'ImportState.failure(message: $message)';
}


}

/// @nodoc
abstract mixin class $ImportFailureCopyWith<$Res> implements $ImportStateCopyWith<$Res> {
  factory $ImportFailureCopyWith(ImportFailure value, $Res Function(ImportFailure) _then) = _$ImportFailureCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ImportFailureCopyWithImpl<$Res>
    implements $ImportFailureCopyWith<$Res> {
  _$ImportFailureCopyWithImpl(this._self, this._then);

  final ImportFailure _self;
  final $Res Function(ImportFailure) _then;

/// Create a copy of ImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ImportFailure(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
