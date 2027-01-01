import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/features/stats/stats_view_model.dart';
import 'package:hair_wash_tracker/domain/models/wash_event.dart';
import 'package:hair_wash_tracker/features/home/home_view_model.dart';
import 'package:hair_wash_tracker/data/repositories/wash_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockDataRepository implements WashRepository {
  List<WashEvent> events = [];
  bool saveCalled = false;
  bool loadCalled = false;
  bool clearCalled = false;

  @override
  Future<List<WashEvent>> loadWashEvents() async {
    loadCalled = true;
    return events;
  }

  @override
  Future<void> saveWashEvents(List<WashEvent> events) async {
    saveCalled = true;
    this.events = List.from(events);
  }

  @override
  Future<void> clearWashEvents() async {
    clearCalled = true;
    events.clear();
  }
}

void main() {
  // Ensure SharedPreferences is mocked since ThemePreference uses SharedPreferences.getInstance()
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('StatsViewModel Tests', () {
    late MockDataRepository mockRepository;
    late HomeViewModel home;
    late StatsViewModel stats;

    setUp(() {
      mockRepository = MockDataRepository();
      home = HomeViewModel(repository: mockRepository);
      // The composition root's wiring, minus the widget tree: the stats
      // feature reads the home ViewModel's own history store and shell.
      stats = StatsViewModel(
        history: home.history,
        appViewModel: home.appViewModel,
      );
    });

    test('treated getters expose count, average gap and last date', () async {
      await Future<void>.delayed(Duration.zero);
      expect(stats.treatedWashCount, 0);
      expect(stats.averageTreatedInterval, 0.0);
      expect(stats.lastTreatedWashDate, isNull);

      final first = DateTime(2026, 6, 8);
      final second = DateTime(2026, 6, 22);
      home.toggleWashDay(first);
      home.setWashDetails(first, kind: WashKind.mask);
      home.toggleWashDay(second);
      home.setWashDetails(second, kind: WashKind.treatment);
      // A plain wash in between changes none of the treated figures.
      home.toggleWashDay(DateTime(2026, 6, 15));

      expect(stats.treatedWashCount, 2);
      expect(stats.averageTreatedInterval, 14.0);
      expect(stats.lastTreatedWashDate, DateTime(2026, 6, 22, 12));
    });

    test('averageInterval, medianInterval and nextRecommendedWashDate expose correct values', () async {
      await Future<void>.delayed(Duration.zero);
      expect(stats.averageInterval, 0.0);
      expect(stats.medianInterval, 0.0);
      expect(stats.nextRecommendedWashDate, isNull);

      home.toggleWashDay(DateTime(2026, 7, 2));
      expect(stats.averageInterval, 0.0);
      expect(stats.medianInterval, 0.0);
      // Single event: uses prior of 3 days
      expect(stats.nextRecommendedWashDate, isNotNull);
      expect(
        stats.nextRecommendedWashDate!.isAfter(DateTime(2026, 7, 2, 12, 0, 0)),
        isTrue,
      );

      home.toggleWashDay(DateTime(2026, 7, 6)); // 4 days later
      expect(stats.averageInterval, 4.0);
      expect(stats.medianInterval, 4.0); // same as avg for 1 interval
      // With EWMA, next wash should be after the last wash
      expect(stats.nextRecommendedWashDate, isNotNull);
      expect(
        stats.nextRecommendedWashDate!.isAfter(DateTime(2026, 7, 6, 12, 0, 0)),
        isTrue,
      );
    });

    test(
      'predictedWashDates returns predictions from last wash forward',
      () async {
        await Future<void>.delayed(Duration.zero);
        expect(stats.predictedWashDates, isEmpty);

        home.toggleWashDay(DateTime(2026, 7, 2));
        home.toggleWashDay(DateTime(2026, 7, 5)); // 3-day interval

        final predicted = stats.predictedWashDates;
        expect(predicted, isNotEmpty);

        // All predictions should be after the last wash
        for (final date in predicted) {
          expect(date.isAfter(DateTime(2026, 7, 5, 12, 0, 0)), isTrue);
        }
      },
    );

    test('isPredictedWashDay returns true for predicted dates', () async {
      await Future<void>.delayed(Duration.zero);
      home.toggleWashDay(DateTime(2026, 7, 2));
      home.toggleWashDay(DateTime(2026, 7, 5)); // 3-day interval

      // predictedWashDates only includes future dates
      // So check that the first predicted date returns true
      final predicted = stats.predictedWashDates;
      if (predicted.isNotEmpty) {
        expect(stats.isPredictedWashDay(predicted.first), isTrue);
      }

      // A non-predicted day should return false
      expect(stats.isPredictedWashDay(DateTime(2020, 1, 1)), isFalse);

      // Past wash days should not be marked as predicted
      expect(stats.isPredictedWashDay(DateTime(2026, 7, 2)), isFalse);
      expect(stats.isPredictedWashDay(DateTime(2026, 7, 5)), isFalse);
    });

    test('predictedWashDates cannot mutate the cached prediction', () async {
      await Future<void>.delayed(Duration.zero);
      home.toggleWashDay(DateTime(2026, 7, 2));

      final dates = stats.predictedWashDates;
      expect(dates, isNotEmpty);
      expect(() => dates.add(DateTime(2030)), throwsUnsupportedError);
    });

    test('cached prediction is invalidated when a wash day changes', () async {
      await Future<void>.delayed(Duration.zero);

      home.toggleWashDay(DateTime(2026, 7, 2));
      final before = stats.predictedWashDates;

      home.toggleWashDay(DateTime(2026, 7, 5));
      final after = stats.predictedWashDates;

      expect(identical(before, after), isFalse);
      expect(after, isNotEmpty);
      for (final date in after) {
        expect(date.isAfter(DateTime(2026, 7, 5, 12)), isTrue);
      }
      expect(stats.isPredictedWashDay(after.first), isTrue);
    });
  });
}
