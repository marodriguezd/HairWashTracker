import 'models/wash_event.dart';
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
    final intervals = getIntervalsDays(events);
    if (intervals.isEmpty) return 0.0;

    var totalDays = 0.0;
    for (final gap in intervals) {
      totalDays += gap.toDouble();
    }

    return totalDays / intervals.length;
  }

  /// Calculates the median interval between washes.
  /// Less sensitive to outliers than the average.
  /// Returns 0.0 if there are fewer than 2 events.
  static double getMedianIntervalDays(List<WashEvent> events) {
    final intervals = getIntervalsDays(events);
    if (intervals.isEmpty) return 0.0;

    // Whole-day gaps convert to doubles exactly, so the shared median sees
    // the same sample the old inline sort did.
    return WashPredictiveModel.medianOf([
      for (final gap in intervals) gap.toDouble(),
    ]);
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
        civilDayDiff(sortedEvents[i].date, sortedEvents[i + 1].date),
    ];
  }

  /// The treated washes (mask or treatment) in [events], oldest first:
  /// the sub-history the treated-wash statistics below derive from. The
  /// kind is a label on a wash, never a second history — every statistic
  /// above keeps counting treated washes like any other.
  static List<WashEvent> _treatedWashes(List<WashEvent> events) {
    return [
      for (final event in events)
        if (event.isTreated) event,
    ]..sort((a, b) => a.date.compareTo(b.date));
  }

  /// How many washes were treated ones (mask or treatment).
  static int getTreatedWashCount(List<WashEvent> events) =>
      _treatedWashes(events).length;

  /// Whole calendar days between consecutive treated washes, oldest
  /// first: the treated-only view of the single interval series.
  static List<int> getTreatedIntervalsDays(List<WashEvent> events) =>
      getIntervalsDays(_treatedWashes(events));

  /// Average gap between treated washes; 0.0 with fewer than two,
  /// matching [getAverageIntervalDays]' contract.
  static double getAverageTreatedIntervalDays(List<WashEvent> events) =>
      getAverageIntervalDays(_treatedWashes(events));

  /// The most recent treated wash, or null when there is none.
  static DateTime? getLastTreatedWashDate(List<WashEvent> events) {
    final treated = _treatedWashes(events);
    return treated.isEmpty ? null : treated.last.date;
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

    final target = WashPredictiveModel.predict(events).adaptiveIntervalDays
        .round();
    final limit = target + streakGraceDays;

    var run = 1;
    var best = 1;
    for (final gap in getIntervalsDays(events)) {
      run = gap <= limit ? run + 1 : 1;
      if (run > best) best = run;
    }
    return (current: run, best: best);
  }

  static DateTime _getStartOfWeek(DateTime date) {
    final daysFromMonday = date.weekday - 1;
    return DateTime(date.year, date.month, date.day - daysFromMonday);
  }
}
