import 'dart:math';

import '../models/wash_event.dart';
import '../models/prediction_result.dart';

/// Predictive model for estimating future wash dates based on user history.
///
/// Cold start: with no history the model falls back to [priorIntervalDays].
/// As washes accumulate, an EWMA over outlier-clipped (winsorized) intervals
/// takes over, so one-off gaps (e.g. vacations) cannot drag the estimate.
class WashPredictiveModel {
  WashPredictiveModel._();

  /// Default interval in days used before enough history exists.
  static const double priorIntervalDays = 3.0;

  /// Hard bounds for any interval estimate.
  static const double minIntervalDays = 1.0;
  static const double maxIntervalDays = 90.0;

  /// Floor for the MAD scale so tight rhythms still clip vacation gaps.
  static const double minScaleDays = 0.5;

  /// Predicts future wash dates based on a history of wash events.
  ///
  /// [today] fixes the reference day; it defaults to the current day and
  /// exists so tests can pin "now" instead of depending on the wall clock.
  static PredictionResult predict(List<WashEvent> events, {DateTime? today}) {
    final reference = today ?? DateTime.now();
    // Anchor at noon like every stored event so the predicted day does not
    // shift across DST or time-of-day boundaries.
    final todayNoon = DateTime(
      reference.year,
      reference.month,
      reference.day,
      12,
    );
    if (events.isEmpty) {
      return PredictionResult(
        nextWashDate: DateTime(
          todayNoon.year,
          todayNoon.month,
          todayNoon.day + priorIntervalDays.round(),
          12,
        ),
        predictedDates: [],
        adaptiveIntervalDays: priorIntervalDays,
        confidence: PredictionConfidence.low,
        trendSlope: 0.0,
      );
    }

    final sortedEvents = List<WashEvent>.from(events)
      ..sort((a, b) => a.date.compareTo(b.date));

    final intervals = <double>[];
    for (int i = 1; i < sortedEvents.length; i++) {
      intervals.add(
        _intervalDays(sortedEvents[i - 1].date, sortedEvents[i].date),
      );
    }

    // Outlier control: clip one-off gaps to median +/- 3*MAD before any
    // averaging, so vacations or missed logs skew neither level nor trend.
    final winsorized = _winsorize(intervals);
    final clippedCount = _countClipped(intervals, winsorized);

    final ewma = _computeEWMA(winsorized);
    final trendSlope = _computeTrendSlope(winsorized);

    var adjustedInterval = ewma + trendSlope * 0.5;
    adjustedInterval = adjustedInterval.clamp(minIntervalDays, maxIntervalDays);

    final preferredWeekday = _computePreferredWeekday(sortedEvents);
    final confidence = _computeConfidence(intervals.length, clippedCount);

    final lastWashDate = sortedEvents.last.date;
    final intervalHours = (adjustedInterval * 24.0).round();

    // One step of the prediction chain: advance by the adaptive interval,
    // re-anchor to local noon (an absolute-hours step lands at 11:00/13:00
    // across a DST switch), then apply the weekday affinity.
    DateTime stepFrom(DateTime from) {
      final raw = from.add(Duration(hours: intervalHours));
      final noon = DateTime(raw.year, raw.month, raw.day, 12);
      return _adjustForWeekday(noon, preferredWeekday, adjustedInterval);
    }

    // A weekday shift can pull a short step back onto the same day; forcing
    // the chain to advance at least one day keeps every loop below finite.
    DateTime advance(DateTime from) {
      final stepped = stepFrom(from);
      if (dayKeyOf(stepped) > dayKeyOf(from)) return stepped;
      return DateTime(from.year, from.month, from.day + 1, 12);
    }

    var nextWashDate = stepFrom(lastWashDate);
    // A missed stretch must not leave the recommendation in the past: roll
    // the chain forward in adaptive steps until it reaches today, so the
    // "next wash" is always today or in the future.
    while (dayKeyOf(nextWashDate) < dayKeyOf(todayNoon)) {
      nextWashDate = advance(nextWashDate);
    }

    final predictedDates = <DateTime>[];
    var currentPred = nextWashDate;
    // The 90-day horizon starts at the (possibly rolled) next wash, so a
    // stale history still yields a full window of upcoming dates.
    final maxDate = DateTime(
      nextWashDate.year,
      nextWashDate.month,
      nextWashDate.day + 90,
      12,
    );

    for (int i = 0; i < 12; i++) {
      if (currentPred.isAfter(maxDate)) break;
      predictedDates.add(currentPred);

      currentPred = advance(currentPred);
    }

    return PredictionResult(
      nextWashDate: nextWashDate,
      predictedDates: predictedDates,
      adaptiveIntervalDays: adjustedInterval,
      confidence: confidence,
      preferredWeekday: preferredWeekday,
      trendSlope: trendSlope,
    );
  }

  static double _computeEWMA(
    List<double> intervals, {
    double alpha = 0.3,
    double prior = priorIntervalDays,
  }) {
    if (intervals.isEmpty) return prior;
    double ewma = prior;
    for (final interval in intervals) {
      ewma = alpha * interval + (1 - alpha) * ewma;
    }
    return ewma.clamp(minIntervalDays, maxIntervalDays);
  }

  /// Median of a non-empty sample.
  static double _median(List<double> values) {
    final sorted = List<double>.from(values)..sort();
    final n = sorted.length;
    if (n.isOdd) return sorted[n ~/ 2];
    return (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2.0;
  }

  /// Winsorizes intervals to [minIntervalDays, median + 3 * scale] where
  /// scale is MAD floored at [minScaleDays]. Returns a new list; a single
  /// interval can never be an outlier (there is no baseline yet).
  static List<double> _winsorize(List<double> intervals) {
    if (intervals.length < 2) return List<double>.from(intervals);
    final median = _median(intervals);
    final deviations = intervals
        .map((x) => (x - median).abs())
        .toList(growable: false);
    final scale = max(_median(deviations), minScaleDays);
    final cap = median + 3 * scale;
    return intervals
        .map((x) => x.clamp(minIntervalDays, cap))
        .toList(growable: false);
  }

  /// Counts how many intervals winsorization actually altered.
  static int _countClipped(List<double> raw, List<double> clipped) {
    var count = 0;
    for (int i = 0; i < raw.length; i++) {
      if ((raw[i] - clipped[i]).abs() > 1e-9) count++;
    }
    return count;
  }

  static double _computeTrendSlope(List<double> intervals) {
    if (intervals.length < 3) return 0.0;

    final n = min(5, intervals.length);
    final recentIntervals = intervals.sublist(intervals.length - n);

    double sumX = 0.0;
    double sumY = 0.0;
    double sumXY = 0.0;
    double sumX2 = 0.0;

    for (int i = 0; i < n; i++) {
      final x = i.toDouble();
      final y = recentIntervals[i];
      sumX += x;
      sumY += y;
      sumXY += x * y;
      sumX2 += x * x;
    }

    final denominator = (n * sumX2 - sumX * sumX);
    if (denominator == 0) return 0.0;

    final slope = (n * sumXY - sumX * sumY) / denominator;
    return slope.clamp(-2.0, 2.0);
  }

  static int? _computePreferredWeekday(List<WashEvent> events) {
    if (events.length < 5) return null;

    final counts = <int, int>{};
    for (final event in events) {
      final wd = event.date.weekday;
      counts[wd] = (counts[wd] ?? 0) + 1;
    }

    int maxCount = 0;
    int? maxWeekday;

    for (final entry in counts.entries) {
      if (entry.value > maxCount) {
        maxCount = entry.value;
        maxWeekday = entry.key;
      }
    }

    if (maxCount >= events.length * 0.3) {
      return maxWeekday;
    }

    return null;
  }

  static DateTime _adjustForWeekday(
    DateTime baseDate,
    int? preferredWeekday,
    double intervalDays,
  ) {
    if (preferredWeekday == null) return baseDate;

    int diff = preferredWeekday - baseDate.weekday;

    if (diff > 3) {
      diff -= 7;
    } else if (diff < -3) {
      diff += 7;
    }

    // The shift cap is half the interval (at most 2 days), not 30% of it:
    // the 30% cap made a one-day shift unreachable for the common 3-day
    // rhythm (1 > 0.9), so the affinity never actually moved a date. Half
    // the interval still keeps the shifted date closer to its own cycle
    // than to the neighbouring one, and intervals under 2 days are too
    // tight to shift without colliding with the previous wash.
    if (intervalDays < 2) return baseDate;
    final maxShift = min(2, (intervalDays * 0.5).floor());
    if (diff != 0 && diff.abs() <= maxShift) {
      return DateTime(baseDate.year, baseDate.month, baseDate.day + diff, 12);
    }

    return baseDate;
  }

  /// Whole calendar days between two noon-anchored events.
  ///
  /// Matches the statistics calculator: comparing the civil dates in UTC,
  /// where no clock shift exists, keeps a DST switch from shrinking a
  /// 3-day interval to 2.96 days, which is what absolute-hour arithmetic
  /// (`difference().inHours / 24`) produced.
  static double _intervalDays(DateTime earlier, DateTime later) {
    final from = DateTime.utc(earlier.year, earlier.month, earlier.day);
    final to = DateTime.utc(later.year, later.month, later.day);
    return to.difference(from).inDays.toDouble();
  }

  /// Confidence grows with sample size; each clipped outlier indicates a
  /// noisier history, so it downgrades the level by one step.
  static PredictionConfidence _computeConfidence(
    int intervalCount,
    int clippedCount,
  ) {
    final PredictionConfidence base;
    if (intervalCount <= 1) {
      base = PredictionConfidence.low;
    } else if (intervalCount <= 4) {
      base = PredictionConfidence.medium;
    } else {
      base = PredictionConfidence.high;
    }
    if (clippedCount == 0) return base;
    switch (base) {
      case PredictionConfidence.high:
        return PredictionConfidence.medium;
      case PredictionConfidence.medium:
        return PredictionConfidence.low;
      case PredictionConfidence.low:
        return PredictionConfidence.low;
    }
  }
}
