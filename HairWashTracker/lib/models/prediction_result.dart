import 'package:freezed_annotation/freezed_annotation.dart';

part 'prediction_result.freezed.dart';

// The first model on the freezed codegen adopted by the MVVM migration:
// the generated companion (equality, copyWith, unmodifiable list view) is
// committed next to this file, so no call site had to change.
@freezed
abstract class PredictionResult with _$PredictionResult {
  const factory PredictionResult({
    required DateTime nextWashDate,

    /// List of predicted future wash dates (up to 12, within 90 days).
    required List<DateTime> predictedDates,
    required double adaptiveIntervalDays,
    required PredictionConfidence confidence,

    /// Day-of-week affinity: the weekday (1=Mon..7=Sun) the user washes most, or null.
    int? preferredWeekday,

    /// Trend slope: positive = intervals increasing, negative = decreasing, ~0 = stable.
    required double trendSlope,
  }) = _PredictionResult;
}

enum PredictionConfidence { low, medium, high }
