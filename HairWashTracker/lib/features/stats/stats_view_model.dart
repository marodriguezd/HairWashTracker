import 'package:material_ui/material_ui.dart';

import '../../app/app_view_model.dart';
import '../../models/prediction_result.dart';
import '../../providers/wash_history.dart';
import '../../utils/statistics_calculator.dart';

/// ViewModel for the stats feature: every statistic and the prediction
/// surface the stats page renders.
///
/// The numbers are computed from the shared [WashHistory] — the single
/// in-memory copy of the history — and the prediction itself comes from
/// that store's cache, so this feature never keeps a second copy of the
/// events or a second prediction computation. The algorithms
/// ([StatisticsCalculator], and the predictive model behind the store)
/// are untouched by the migration; only their caller changed (MVVM
/// migration, plan piece P4).
///
/// Change notifications are forwarded from both sources: the history,
/// so a wash logged on the calendar refreshes the figures, and the app
/// shell, so a language change re-renders the page's strings.
class StatsViewModel extends ChangeNotifier {
  final WashHistory _history;
  final AppViewModel _appViewModel;
  bool _disposed = false;

  StatsViewModel({required this._history, required this._appViewModel}) {
    _history.addListener(_forwardChange);
    _appViewModel.addListener(_forwardChange);
  }

  void _forwardChange() {
    if (_disposed) return;
    notifyListeners();
  }

  /// Localized string lookup for the effective UI language, delegated
  /// to the [AppViewModel], which owns the language state.
  String tr(String key) => _appViewModel.tr(key);

  /// The month the calendar is focused on; the month count below and
  /// its label follow it as the user navigates.
  DateTime get focusedDay => _history.focusedDay;

  int get totalWashes => StatisticsCalculator.getTotalWashes(_history.events);

  int get currentWeekWashes =>
      StatisticsCalculator.getWashesForWeek(_history.events, DateTime.now());

  int get currentMonthWashes =>
      StatisticsCalculator.getWashesForMonth(_history.events, focusedDay);

  double get averageInterval =>
      StatisticsCalculator.getAverageIntervalDays(_history.events);

  double get medianInterval =>
      StatisticsCalculator.getMedianIntervalDays(_history.events);

  ({int current, int best}) get washStreaks =>
      StatisticsCalculator.getStreaks(_history.events);

  List<int> get intervalHistory =>
      StatisticsCalculator.getIntervalsDays(_history.events);

  PredictionResult get prediction => _history.prediction;

  DateTime? get nextRecommendedWashDate => _history.nextRecommendedWashDate;

  List<DateTime> get predictedWashDates => _history.predictedWashDates;

  PredictionConfidence get predictionConfidence =>
      _history.predictionConfidence;

  double get adaptiveInterval => _history.adaptiveInterval;

  double get trendSlope => _history.trendSlope;

  int? get preferredWeekday => _history.preferredWeekday;

  bool isPredictedWashDay(DateTime day) => _history.isPredictedWashDay(day);

  @override
  void dispose() {
    _disposed = true;
    _history.removeListener(_forwardChange);
    _appViewModel.removeListener(_forwardChange);
    super.dispose();
  }
}
