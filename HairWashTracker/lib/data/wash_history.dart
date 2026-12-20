import 'package:material_ui/material_ui.dart';

import '../domain/models/prediction_result.dart';
import '../domain/models/wash_event.dart';
import '../domain/wash_predictive_model.dart';

/// The in-memory wash history: the single copy of the event list every
/// feature reads while the app runs.
///
/// Persistence stays with WashRepository — it loads and saves the list —
/// but the loaded list itself, the calendar's focused month and every
/// cache derived from the list live here, so the home and stats features
/// can never hold divergent copies of the history or compute the
/// prediction twice. The migration plan's end state folds this store
/// into the repository layer; it is a separate class for now so the
/// persistence interface and its test doubles keep their shape while
/// the features split around it (MVVM migration, plan piece P4).
class WashHistory extends ChangeNotifier {
  List<WashEvent> _events = [];

  /// The month the calendar is looking at, in the same local-noon frame
  /// as every stored event. It lives with the history because it is a
  /// lens on it: the calendar navigates it, the stats feature aggregates
  /// by it and the home card labels its count by it.
  DateTime _focusedDay = DateTime.now();

  // The calendar renders ~42 cells per frame and the stats page reads
  // the prediction through several getters. Both are pure functions of
  // the event list, so they are cached and invalidated only when that
  // list changes.
  PredictionResult? _prediction;
  Set<int>? _washDayKeys;
  Set<int>? _predictedDayKeys;
  List<DateTime>? _predictedDates;

  /// The loaded history. Unmodifiable: mutation goes through this
  /// class's methods, so the derived caches can never be left
  /// describing a list that no longer exists.
  List<WashEvent> get events => List.unmodifiable(_events);

  DateTime get focusedDay => _focusedDay;

  PredictionResult get prediction =>
      _prediction ??= WashPredictiveModel.predict(_events);

  DateTime? get nextRecommendedWashDate =>
      _events.isEmpty ? null : prediction.nextWashDate;

  /// Defensive unmodifiable copy: the underlying list belongs to the
  /// cached [PredictionResult] and mutating it would corrupt every
  /// later read.
  List<DateTime> get predictedWashDates =>
      _predictedDates ??= List.unmodifiable(prediction.predictedDates);

  PredictionConfidence get predictionConfidence => prediction.confidence;

  double get adaptiveInterval => prediction.adaptiveIntervalDays;

  double get trendSlope => prediction.trendSlope;

  int? get preferredWeekday => prediction.preferredWeekday;

  Set<int> get _washDays =>
      _washDayKeys ??= _events.map((event) => event.dayKey).toSet();

  Set<int> get _predictedDays =>
      _predictedDayKeys ??= prediction.predictedDates.map(dayKeyOf).toSet();

  List<WashEvent> getEventsForDay(DateTime day) {
    final key = dayKeyOf(day);
    if (!_washDays.contains(key)) return const [];
    return List.unmodifiable(_events.where((event) => event.dayKey == key));
  }

  bool isWashDay(DateTime day) => _washDays.contains(dayKeyOf(day));

  /// Whether the wash on [day] carries a note or products. The calendar
  /// reads this per cell, so it goes through the day-key set first and
  /// only touches the event list for actual wash days.
  bool hasWashDetails(DateTime day) {
    if (!_washDays.contains(dayKeyOf(day))) return false;
    return getEventsForDay(day).first.hasDetails;
  }

  bool isPredictedWashDay(DateTime day) =>
      _predictedDays.contains(dayKeyOf(day));

  /// Replaces the whole history with [events] loaded from storage,
  /// collapsing duplicate days into one event: imported or restored
  /// duplicates would otherwise double-count statistics.
  ///
  /// This is the load path, so it does not notify on its own: the owner
  /// publishes the change once the load has fully landed, exactly where
  /// the old controller notified after setting its list. The user-action
  /// mutations below are complete changes and notify themselves.
  void replaceEvents(Iterable<WashEvent> events) {
    final seen = <int>{};
    _events = [
      for (final event in events)
        if (seen.add(event.dayKey)) event,
    ];
    _invalidateDerived();
  }

  /// Adds [day]'s wash when absent and removes it when present. The
  /// future-day refusal stays with the caller: it is an interaction
  /// rule, not a property of the history.
  void toggleDay(DateTime day) {
    final key = dayKeyOf(day);
    if (_washDays.contains(key)) {
      _events.removeWhere((event) => event.dayKey == key);
    } else {
      _events.add(WashEvent.create(date: day));
    }
    _invalidateDerived();
    notifyListeners();
  }

  /// Swaps in [event] as the record of its day, e.g. after its details
  /// were edited. Derived caches key on dates only, and the date did
  /// not change, so the prediction and day sets stay valid.
  void replaceEvent(WashEvent event) {
    final index = _events.indexWhere((e) => e.dayKey == event.dayKey);
    if (index < 0) return;
    _events[index] = event;
    notifyListeners();
  }

  /// Keeps the focused day in the same local-noon frame as every stored
  /// event: the calendar's page callback hands back UTC instants, which
  /// would leak a midnight instant into month counts and later date
  /// arithmetic.
  void setFocusedDay(DateTime day) {
    _focusedDay = DateTime(day.year, day.month, day.day, 12);
    notifyListeners();
  }

  void previousMonth() => _shiftFocusedMonth(-1);

  void nextMonth() => _shiftFocusedMonth(1);

  /// Shifts the focused month while clamping the day to the target
  /// month's length, so Jan 31 → Feb 28 instead of overflowing into
  /// March.
  void _shiftFocusedMonth(int delta) {
    final firstOfTarget = DateTime(
      _focusedDay.year,
      _focusedDay.month + delta,
      1,
    );
    final daysInTarget = DateTime(
      firstOfTarget.year,
      firstOfTarget.month + 1,
      0,
    ).day;
    final day = _focusedDay.day > daysInTarget ? daysInTarget : _focusedDay.day;
    _focusedDay = DateTime(firstOfTarget.year, firstOfTarget.month, day, 12);
    notifyListeners();
  }

  void _invalidateDerived() {
    _prediction = null;
    _washDayKeys = null;
    _predictedDayKeys = null;
    _predictedDates = null;
  }
}
