// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wash_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WashEvent implements DiagnosticableTreeMixin {

 DateTime get date;/// Optional free-text note for the wash; `null` when the user wrote
/// nothing, so "no note" and "blank note" stay the same state everywhere.
 String? get note;/// Products used for the wash, in the order the user entered them.
 List<String> get products;/// The kind of wash. [WashKind.simple] is the default everywhere:
/// quick logging paths (calendar tap, widget, shortcut) record a
/// simple wash without asking, and a stored event without the field
/// reads back as simple (design decisions 3 and 4).
 WashKind get kind;
/// Create a copy of WashEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WashEventCopyWith<WashEvent> get copyWith => _$WashEventCopyWithImpl<WashEvent>(this as WashEvent, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as WashEvent;
  properties
    ..add(DiagnosticsProperty('type', 'WashEvent'))
    ..add(DiagnosticsProperty('date', _this.date))..add(DiagnosticsProperty('note', _this.note))..add(DiagnosticsProperty('products', _this.products))..add(DiagnosticsProperty('kind', _this.kind));
}



@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as WashEvent;
  return 'WashEvent(date: ${_this.date}, note: ${_this.note}, products: ${_this.products}, kind: ${_this.kind})';
}


}

/// @nodoc
abstract mixin class $WashEventCopyWith<$Res>  {
  factory $WashEventCopyWith(WashEvent value, $Res Function(WashEvent) _then) = _$WashEventCopyWithImpl;
@useResult
$Res call({
 DateTime date, String? note, List<String> products, WashKind kind
});




}
/// @nodoc
class _$WashEventCopyWithImpl<$Res>
    implements $WashEventCopyWith<$Res> {
  _$WashEventCopyWithImpl(this._self, this._then);

  final WashEvent _self;
  final $Res Function(WashEvent) _then;

/// Create a copy of WashEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? note = freezed,Object? products = null,Object? kind = null,}) {
  return _then(WashEvent(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<String>,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as WashKind,
  ));
}

}


/// Adds pattern-matching-related methods to [WashEvent].
extension WashEventPatterns on WashEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WashEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WashEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WashEvent value)  $default,){
final _that = this;
switch (_that) {
case _WashEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WashEvent value)?  $default,){
final _that = this;
switch (_that) {
case _WashEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  String? note,  List<String> products,  WashKind kind)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WashEvent() when $default != null:
return $default(_that.date,_that.note,_that.products,_that.kind);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  String? note,  List<String> products,  WashKind kind)  $default,) {final _that = this;
switch (_that) {
case _WashEvent():
return $default(_that.date,_that.note,_that.products,_that.kind);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  String? note,  List<String> products,  WashKind kind)?  $default,) {final _that = this;
switch (_that) {
case _WashEvent() when $default != null:
return $default(_that.date,_that.note,_that.products,_that.kind);case _:
  return null;

}
}

}

/// @nodoc


class _WashEvent extends WashEvent with DiagnosticableTreeMixin {
  const _WashEvent({required this.date, this.note,  List<String> products = const <String>[], this.kind = WashKind.simple}): _products = products,super._();
  

@override final  DateTime date;
/// Optional free-text note for the wash; `null` when the user wrote
/// nothing, so "no note" and "blank note" stay the same state everywhere.
@override final  String? note;
/// Products used for the wash, in the order the user entered them.
 final  List<String> _products;
/// Products used for the wash, in the order the user entered them.
@override@JsonKey() List<String> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

/// The kind of wash. [WashKind.simple] is the default everywhere:
/// quick logging paths (calendar tap, widget, shortcut) record a
/// simple wash without asking, and a stored event without the field
/// reads back as simple (design decisions 3 and 4).
@override@JsonKey() final  WashKind kind;

/// Create a copy of WashEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WashEventCopyWith<_WashEvent> get copyWith => __$WashEventCopyWithImpl<_WashEvent>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'WashEvent'))
    ..add(DiagnosticsProperty('date', date))..add(DiagnosticsProperty('note', note))..add(DiagnosticsProperty('products', products))..add(DiagnosticsProperty('kind', kind));
}



@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'WashEvent(date: $date, note: $note, products: $products, kind: $kind)';
}


}

/// @nodoc
abstract mixin class _$WashEventCopyWith<$Res> implements $WashEventCopyWith<$Res> {
  factory _$WashEventCopyWith(_WashEvent value, $Res Function(_WashEvent) _then) = __$WashEventCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, String? note, List<String> products, WashKind kind
});




}
/// @nodoc
class __$WashEventCopyWithImpl<$Res>
    implements _$WashEventCopyWith<$Res> {
  __$WashEventCopyWithImpl(this._self, this._then);

  final _WashEvent _self;
  final $Res Function(_WashEvent) _then;

/// Create a copy of WashEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? note = freezed,Object? products = null,Object? kind = null,}) {
  return _then(_WashEvent(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<String>,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as WashKind,
  ));
}


}

// dart format on
