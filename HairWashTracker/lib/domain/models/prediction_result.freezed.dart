// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prediction_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PredictionResult {

 DateTime get nextWashDate;/// List of predicted future wash dates (up to 12, within 90 days).
 List<DateTime> get predictedDates; double get adaptiveIntervalDays; PredictionConfidence get confidence;/// Day-of-week affinity: the weekday (1=Mon..7=Sun) the user washes most, or null.
 int? get preferredWeekday;/// Trend slope: positive = intervals increasing, negative = decreasing, ~0 = stable.
 double get trendSlope;
/// Create a copy of PredictionResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PredictionResultCopyWith<PredictionResult> get copyWith => _$PredictionResultCopyWithImpl<PredictionResult>(this as PredictionResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PredictionResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PredictionResult&&(identical(other.nextWashDate, _this.nextWashDate) || other.nextWashDate == _this.nextWashDate)&&const DeepCollectionEquality().equals(other.predictedDates, _this.predictedDates)&&(identical(other.adaptiveIntervalDays, _this.adaptiveIntervalDays) || other.adaptiveIntervalDays == _this.adaptiveIntervalDays)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence)&&(identical(other.preferredWeekday, _this.preferredWeekday) || other.preferredWeekday == _this.preferredWeekday)&&(identical(other.trendSlope, _this.trendSlope) || other.trendSlope == _this.trendSlope));
}


@override
int get hashCode {
  final _this = this as PredictionResult;
  return Object.hash(runtimeType,_this.nextWashDate,const DeepCollectionEquality().hash(_this.predictedDates),_this.adaptiveIntervalDays,_this.confidence,_this.preferredWeekday,_this.trendSlope);
}

@override
String toString() {
  final _this = this as PredictionResult;
  return 'PredictionResult(nextWashDate: ${_this.nextWashDate}, predictedDates: ${_this.predictedDates}, adaptiveIntervalDays: ${_this.adaptiveIntervalDays}, confidence: ${_this.confidence}, preferredWeekday: ${_this.preferredWeekday}, trendSlope: ${_this.trendSlope})';
}


}

/// @nodoc
abstract mixin class $PredictionResultCopyWith<$Res>  {
  factory $PredictionResultCopyWith(PredictionResult value, $Res Function(PredictionResult) _then) = _$PredictionResultCopyWithImpl;
@useResult
$Res call({
 DateTime nextWashDate, List<DateTime> predictedDates, double adaptiveIntervalDays, PredictionConfidence confidence, int? preferredWeekday, double trendSlope
});




}
/// @nodoc
class _$PredictionResultCopyWithImpl<$Res>
    implements $PredictionResultCopyWith<$Res> {
  _$PredictionResultCopyWithImpl(this._self, this._then);

  final PredictionResult _self;
  final $Res Function(PredictionResult) _then;

/// Create a copy of PredictionResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nextWashDate = null,Object? predictedDates = null,Object? adaptiveIntervalDays = null,Object? confidence = null,Object? preferredWeekday = freezed,Object? trendSlope = null,}) {
  return _then(PredictionResult(
nextWashDate: null == nextWashDate ? _self.nextWashDate : nextWashDate // ignore: cast_nullable_to_non_nullable
as DateTime,predictedDates: null == predictedDates ? _self.predictedDates : predictedDates // ignore: cast_nullable_to_non_nullable
as List<DateTime>,adaptiveIntervalDays: null == adaptiveIntervalDays ? _self.adaptiveIntervalDays : adaptiveIntervalDays // ignore: cast_nullable_to_non_nullable
as double,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as PredictionConfidence,preferredWeekday: freezed == preferredWeekday ? _self.preferredWeekday : preferredWeekday // ignore: cast_nullable_to_non_nullable
as int?,trendSlope: null == trendSlope ? _self.trendSlope : trendSlope // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PredictionResult].
extension PredictionResultPatterns on PredictionResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PredictionResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PredictionResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PredictionResult value)  $default,){
final _that = this;
switch (_that) {
case _PredictionResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PredictionResult value)?  $default,){
final _that = this;
switch (_that) {
case _PredictionResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime nextWashDate,  List<DateTime> predictedDates,  double adaptiveIntervalDays,  PredictionConfidence confidence,  int? preferredWeekday,  double trendSlope)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PredictionResult() when $default != null:
return $default(_that.nextWashDate,_that.predictedDates,_that.adaptiveIntervalDays,_that.confidence,_that.preferredWeekday,_that.trendSlope);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime nextWashDate,  List<DateTime> predictedDates,  double adaptiveIntervalDays,  PredictionConfidence confidence,  int? preferredWeekday,  double trendSlope)  $default,) {final _that = this;
switch (_that) {
case _PredictionResult():
return $default(_that.nextWashDate,_that.predictedDates,_that.adaptiveIntervalDays,_that.confidence,_that.preferredWeekday,_that.trendSlope);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime nextWashDate,  List<DateTime> predictedDates,  double adaptiveIntervalDays,  PredictionConfidence confidence,  int? preferredWeekday,  double trendSlope)?  $default,) {final _that = this;
switch (_that) {
case _PredictionResult() when $default != null:
return $default(_that.nextWashDate,_that.predictedDates,_that.adaptiveIntervalDays,_that.confidence,_that.preferredWeekday,_that.trendSlope);case _:
  return null;

}
}

}

/// @nodoc


class _PredictionResult implements PredictionResult {
  const _PredictionResult({required this.nextWashDate, required  List<DateTime> predictedDates, required this.adaptiveIntervalDays, required this.confidence, this.preferredWeekday, required this.trendSlope}): _predictedDates = predictedDates;
  

@override final  DateTime nextWashDate;
/// List of predicted future wash dates (up to 12, within 90 days).
 final  List<DateTime> _predictedDates;
/// List of predicted future wash dates (up to 12, within 90 days).
@override List<DateTime> get predictedDates {
  if (_predictedDates is EqualUnmodifiableListView) return _predictedDates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_predictedDates);
}

@override final  double adaptiveIntervalDays;
@override final  PredictionConfidence confidence;
/// Day-of-week affinity: the weekday (1=Mon..7=Sun) the user washes most, or null.
@override final  int? preferredWeekday;
/// Trend slope: positive = intervals increasing, negative = decreasing, ~0 = stable.
@override final  double trendSlope;

/// Create a copy of PredictionResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PredictionResultCopyWith<_PredictionResult> get copyWith => __$PredictionResultCopyWithImpl<_PredictionResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PredictionResult&&(identical(other.nextWashDate, nextWashDate) || other.nextWashDate == nextWashDate)&&const DeepCollectionEquality().equals(other.predictedDates, _predictedDates)&&(identical(other.adaptiveIntervalDays, adaptiveIntervalDays) || other.adaptiveIntervalDays == adaptiveIntervalDays)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.preferredWeekday, preferredWeekday) || other.preferredWeekday == preferredWeekday)&&(identical(other.trendSlope, trendSlope) || other.trendSlope == trendSlope));
}


@override
int get hashCode {
    return Object.hash(runtimeType,nextWashDate,const DeepCollectionEquality().hash(_predictedDates),adaptiveIntervalDays,confidence,preferredWeekday,trendSlope);
}

@override
String toString() {
    return 'PredictionResult(nextWashDate: $nextWashDate, predictedDates: $predictedDates, adaptiveIntervalDays: $adaptiveIntervalDays, confidence: $confidence, preferredWeekday: $preferredWeekday, trendSlope: $trendSlope)';
}


}

/// @nodoc
abstract mixin class _$PredictionResultCopyWith<$Res> implements $PredictionResultCopyWith<$Res> {
  factory _$PredictionResultCopyWith(_PredictionResult value, $Res Function(_PredictionResult) _then) = __$PredictionResultCopyWithImpl;
@override @useResult
$Res call({
 DateTime nextWashDate, List<DateTime> predictedDates, double adaptiveIntervalDays, PredictionConfidence confidence, int? preferredWeekday, double trendSlope
});




}
/// @nodoc
class __$PredictionResultCopyWithImpl<$Res>
    implements _$PredictionResultCopyWith<$Res> {
  __$PredictionResultCopyWithImpl(this._self, this._then);

  final _PredictionResult _self;
  final $Res Function(_PredictionResult) _then;

/// Create a copy of PredictionResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nextWashDate = null,Object? predictedDates = null,Object? adaptiveIntervalDays = null,Object? confidence = null,Object? preferredWeekday = freezed,Object? trendSlope = null,}) {
  return _then(_PredictionResult(
nextWashDate: null == nextWashDate ? _self.nextWashDate : nextWashDate // ignore: cast_nullable_to_non_nullable
as DateTime,predictedDates: null == predictedDates ? _self._predictedDates : predictedDates // ignore: cast_nullable_to_non_nullable
as List<DateTime>,adaptiveIntervalDays: null == adaptiveIntervalDays ? _self.adaptiveIntervalDays : adaptiveIntervalDays // ignore: cast_nullable_to_non_nullable
as double,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as PredictionConfidence,preferredWeekday: freezed == preferredWeekday ? _self.preferredWeekday : preferredWeekday // ignore: cast_nullable_to_non_nullable
as int?,trendSlope: null == trendSlope ? _self.trendSlope : trendSlope // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
