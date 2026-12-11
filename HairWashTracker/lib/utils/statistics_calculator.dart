import '../models/wash_event.dart';
import '../models/prediction_result.dart';
import 'wash_predictive_model.dart';

class StatisticsCalculator {
  static int getTotalWashes(List<WashEvent> events) {
    return events.length;
  }

  static int getWashesForWeek(List<WashEvent> events, DateTime date) {
    // Half-open [start, start + 7d) range on midnight boundaries. Widening the
    // lower bound by a day would count the previous Sunday's noon event.
    final startOfWeek = _getStartOfWeek(date);
    // Calendar arithmetic rather than an absolute 7-day duration: across a DST
    // switch the duration lands on 23:00/01:00 and misplaces the boundary.
    final endOfWeek = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day + 7,
    );

    return events
        .where(
          (event) =>
              !event.date.isBefore(startOfWeek) &&
              event.date.isBefore(endOfWeek),
        )
        .length;
  }

  static int getWashesForMonth(List<WashEvent> events, DateTime date) {
    return events
        .where(
          (event) =>
              event.date.year == date.year && event.date.month == date.month,
        )
        .length;
  }

  static double getAverageIntervalDays(List<WashEvent> events) {
    if (events.length < 2) return 0.0;

    final sortedEvents = List<WashEvent>.from(events)
      ..sort((a, b) => a.date.compareTo(b.date));

    var totalDays = 0.0;
    for (int i = 0; i < sortedEvents.length - 1; i++) {
      totalDays += _intervalDays(
        sortedEvents[i].date,
        sortedEvents[i + 1].date,
      );
    }

    return totalDays / (sortedEvents.length - 1);
  }

  /// Calculates the median interval between washes.
  /// Less sensitive to outliers than the average.
  /// Returns 0.0 if there are fewer than 2 events.
  static double getMedianIntervalDays(List<WashEvent> events) {
    if (events.length < 2) return 0.0;

    final sortedEvents = List<WashEvent>.from(events)
      ..sort((a, b) => a.date.compareTo(b.date));

    final intervals = <double>[];
    for (int i = 0; i < sortedEvents.length - 1; i++) {
      intervals.add(
        _intervalDays(sortedEvents[i].date, sortedEvents[i + 1].date),
      );
    }

    intervals.sort();
    final n = intervals.length;

    if (n.isOdd) {
      return intervals[n ~/ 2];
    } else {
      return (intervals[n ~/ 2 - 1] + intervals[n ~/ 2]) / 2.0;
    }
  }

  /// Whole calendar days between consecutive washes, oldest first.
  ///
  /// This is the single interval series every statistic derives from, so the
  /// streak count and the interval chart can never disagree with the average
  /// or the median about what a gap was.
  static List<int> getIntervalsDays(List<WashEvent> events) {
    if (events.length < 2) return const [];

    final sortedEvents = List<WashEvent>.from(events)
      ..sort((a, b) => a.date.compareTo(b.date));

    return [
      for (int i = 0; i < sortedEvents.length - 1; i++)
        _intervalDays(sortedEvents[i].date, sortedEvents[i + 1].date).round(),
    ];
  }

  /// Grace days added to the rhythm target before a gap counts as breaking
  /// a streak: washing one day late is a slip, not a broken routine.
  static const int streakGraceDays = 1;

  /// Current and best streaks of washes kept "on rhythm".
  ///
  /// A wash is on rhythm when the gap since the previous wash is at most the
  /// current adaptive interval (the same estimate that feeds the prediction,
  /// rounded to whole days) plus [streakGraceDays]. The first wash opens a
  /// streak of 1; an off-rhythm gap restarts the current streak at 1 with
  /// that wash, while the best streak keeps the longest run ever reached.
  ///
  /// Deliberate simplification: today's adaptive interval is applied to the
  /// whole history instead of reconstructing the rhythm in force at each
  /// past wash. The estimate already summarises the routine, and a single
  /// stable yardstick keeps the number explainable to the user.
  static ({int current, int best}) getStreaks(List<WashEvent> events) {
    if (events.length < 2) {
      return (current: events.length, best: events.length);
    }

    final target = getPrediction(events).adaptiveIntervalDays.round();
    final limit = target + streakGraceDays;

    var run = 1;
    var best = 1;
    for (final gap in getIntervalsDays(events)) {
      run = gap <= limit ? run + 1 : 1;
      if (run > best) best = run;
    }
    return (current: run, best: best);
  }

  /// Whole calendar days between two noon-anchored events.
  ///
  /// `Duration.inDays` truncates a 23-hour DST day to zero, which collapsed the
  /// average and median to 0.0 twice a year; comparing the civil dates in UTC,
  /// where no clock shift exists, keeps every calendar day worth one day.
  static double _intervalDays(DateTime earlier, DateTime later) {
    final from = DateTime.utc(earlier.year, earlier.month, earlier.day);
    final to = DateTime.utc(later.year, later.month, later.day);
    return to.difference(from).inDays.toDouble();
  }

  /// Returns the full prediction result from the adaptive model.
  /// Includes confidence level, trend slope, preferred weekday, etc.
  static PredictionResult getPrediction(List<WashEvent> events) {
    return WashPredictiveModel.predict(events);
  }

  static DateTime _getStartOfWeek(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    return DateTime(date.year, date.month, date.day - daysFromMonday);
  }
}
