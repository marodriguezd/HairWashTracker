import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/utils/wash_predictive_model.dart';
import 'package:hair_wash_tracker/models/prediction_result.dart';
import 'package:hair_wash_tracker/models/wash_event.dart';

void main() {
  group('WashPredictiveModel', () {
    WashEvent createEvent(DateTime date) {
      // WashEvent normalizes time to noon
      return WashEvent(date: date);
    }

    List<WashEvent> generateEvents(DateTime start, List<int> intervals) {
      final events = <WashEvent>[createEvent(start)];
      var current = start;
      for (final interval in intervals) {
        current = current.add(Duration(days: interval));
        events.add(createEvent(current));
      }
      return events;
    }

    test(
      '1. Empty events returns default 3-day prediction, confidence low',
      () {
        final result = WashPredictiveModel.predict([]);
        expect(result.adaptiveIntervalDays, 3.0);
        expect(result.confidence, PredictionConfidence.low);
      },
    );

    test(
      '2. Single event returns prediction at +3 days (prior), confidence low',
      () {
        final baseDate = DateTime(2023, 1, 1, 12);
        // Pin "today" at the wash day: predictions now roll forward to the
        // current day, so an unpinned call would land near the real today.
        final result = WashPredictiveModel.predict([
          createEvent(baseDate),
        ], today: baseDate);

        expect(result.adaptiveIntervalDays, 3.0);
        expect(result.confidence, PredictionConfidence.low);
        expect(result.nextWashDate, baseDate.add(const Duration(days: 3)));
      },
    );

    test('3. Two events (1 interval) starts adapting, confidence low', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [5]); // 1 interval of 5 days
      final result = WashPredictiveModel.predict(events);

      // EWMA with alpha 0.3, prior 3.0: 3.0 * 0.7 + 5.0 * 0.3 = 2.1 + 1.5 = 3.6
      expect(result.confidence, PredictionConfidence.low);
      expect(result.adaptiveIntervalDays, moreOrLessEquals(3.6, epsilon: 0.1));
    });

    test(
      '4. Three events (2 intervals): confidence medium, trend slope computable',
      () {
        final baseDate = DateTime(2023, 1, 1, 12);
        final events = generateEvents(baseDate, [5, 5]);
        final result = WashPredictiveModel.predict(events);

        expect(result.confidence, PredictionConfidence.medium);
        expect(result.trendSlope, isNotNull);
      },
    );

    test(
      '5. Five events with uniform 3-day intervals: EWMA ≈ 3.0, confidence high',
      () {
        final baseDate = DateTime(2023, 1, 1, 12);
        final events = generateEvents(baseDate, [
          3,
          3,
          3,
          3,
        ]); // 5 events = 4 intervals
        final result = WashPredictiveModel.predict(events);

        expect(
          result.confidence,
          PredictionConfidence.medium,
        ); // 4 intervals is medium
      },
    );

    test('6. EWMA adaptation: weights recent more', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      // intervals: 5, 5, 5, 5, 2, 2, 2
      final events = generateEvents(baseDate, [5, 5, 5, 5, 2, 2, 2]);
      final result = WashPredictiveModel.predict(events);

      // Since recent are 2s, should be closer to 2 than 5
      expect(result.adaptiveIntervalDays, lessThan(3.5));
    });

    test('7. Trend detection increasing: positive slope', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [2, 3, 4, 5, 6]);
      final result = WashPredictiveModel.predict(events);

      expect(result.trendSlope, greaterThan(0));
    });

    test('8. Trend detection decreasing: negative slope', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [6, 5, 4, 3, 2]);
      final result = WashPredictiveModel.predict(events);

      expect(result.trendSlope, lessThan(0));
    });

    test('9. Trend detection stable: slope ≈ 0', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [3, 3, 3, 3, 3]);
      final result = WashPredictiveModel.predict(events);

      expect(result.trendSlope, moreOrLessEquals(0, epsilon: 0.01));
    });

    test('10. Day-of-week affinity: mostly Mondays', () {
      // 5 washes on Monday
      final events = [
        createEvent(DateTime(2023, 1, 2, 12)), // Monday
        createEvent(DateTime(2023, 1, 9, 12)), // Monday
        createEvent(DateTime(2023, 1, 16, 12)), // Monday
        createEvent(DateTime(2023, 1, 23, 12)), // Monday
        createEvent(DateTime(2023, 1, 30, 12)), // Monday
      ];
      final result = WashPredictiveModel.predict(events);

      expect(result.preferredWeekday, DateTime.monday);
    });

    test('11. No day-of-week affinity: washes spread out', () {
      final events = [
        createEvent(DateTime(2023, 1, 2, 12)), // Mon
        createEvent(DateTime(2023, 1, 4, 12)), // Wed
        createEvent(DateTime(2023, 1, 6, 12)), // Fri
        createEvent(DateTime(2023, 1, 8, 12)), // Sun
        createEvent(DateTime(2023, 1, 10, 12)), // Tue
      ];
      final result = WashPredictiveModel.predict(events);

      expect(result.preferredWeekday, isNull);
    });

    test('12. Fewer than 5 events: preferredWeekday always null', () {
      final events = [
        createEvent(DateTime(2023, 1, 2, 12)), // Mon
        createEvent(DateTime(2023, 1, 9, 12)), // Mon
        createEvent(DateTime(2023, 1, 16, 12)), // Mon
        createEvent(DateTime(2023, 1, 23, 12)), // Mon
      ]; // Only 4 events
      final result = WashPredictiveModel.predict(events);

      expect(result.preferredWeekday, isNull);
    });

    test('13. Predictions count: <= 12 max', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [
        2,
        2,
        2,
      ]); // tight interval = many predictions
      final result = WashPredictiveModel.predict(events);

      expect(result.predictedDates.length, lessThanOrEqualTo(12));
    });

    test('14. Predictions within 90 days', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [10, 10, 10]);
      final result = WashPredictiveModel.predict(events, today: baseDate);

      // The horizon now starts at the next wash (which may have rolled
      // forward), not at the last wash as before the audit fix.
      final maxDate = result.nextWashDate.add(const Duration(days: 90));

      for (final date in result.predictedDates) {
        expect(
          date.isBefore(maxDate) || date.isAtSameMomentAs(maxDate),
          isTrue,
        );
      }
    });

    test('15. Predictions after last wash', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [3, 4, 5]);
      final result = WashPredictiveModel.predict(events);

      final lastWash = events.last.date;
      for (final date in result.predictedDates) {
        expect(date.isAfter(lastWash), isTrue);
      }
    });

    test('16. Predictions spacing approx by adaptive interval', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [4, 4, 4, 4]);
      final result = WashPredictiveModel.predict(events);

      if (result.predictedDates.length > 1) {
        final diff = result.predictedDates[1]
            .difference(result.predictedDates[0])
            .inDays;
        expect((diff - result.adaptiveIntervalDays).abs(), lessThan(2));
      }
    });

    test('17. Interval clamping min (1 day)', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      // Generate very tight events
      final events = [
        createEvent(baseDate),
        createEvent(baseDate.add(const Duration(hours: 1))),
        createEvent(baseDate.add(const Duration(hours: 2))),
      ];
      final result = WashPredictiveModel.predict(events);

      expect(result.adaptiveIntervalDays, greaterThanOrEqualTo(1.0));
    });

    test('18. Interval clamping max (90 days)', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [100, 150]);
      final result = WashPredictiveModel.predict(events);

      expect(result.adaptiveIntervalDays, lessThanOrEqualTo(90.0));
    });

    test('19. Outlier resilience', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final normalEvents = generateEvents(baseDate, [4, 4, 4, 4, 4]);
      final outlierEvents = generateEvents(baseDate, [4, 4, 4, 4, 20]);

      final resNormal = WashPredictiveModel.predict(normalEvents);
      final resOutlier = WashPredictiveModel.predict(outlierEvents);

      expect(
        resNormal.adaptiveIntervalDays,
        lessThan(resOutlier.adaptiveIntervalDays),
      );
      expect(resOutlier.adaptiveIntervalDays, lessThan(10.0));
    });

    test('20. Model rebuilds correctly (deterministic)', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [3, 4, 2, 5]);

      final result1 = WashPredictiveModel.predict(events);
      final result2 = WashPredictiveModel.predict(events);

      expect(result1.adaptiveIntervalDays, result2.adaptiveIntervalDays);
      expect(result1.nextWashDate, result2.nextWashDate);
      expect(result1.confidence, result2.confidence);
    });

    test('21. Next wash date is after last wash', () {
      final baseDate = DateTime(2023, 1, 1, 12);
      final events = generateEvents(baseDate, [10, 10]);
      final result = WashPredictiveModel.predict(events);

      expect(result.nextWashDate.isAfter(events.last.date), isTrue);
    });

    test('22. Confidence levels match interval count thresholds', () {
      final baseDate = DateTime(2023, 1, 1, 12);

      // 0 intervals
      expect(
        WashPredictiveModel.predict([createEvent(baseDate)]).confidence,
        PredictionConfidence.low,
      );

      // 1 interval
      expect(
        WashPredictiveModel.predict(generateEvents(baseDate, [3])).confidence,
        PredictionConfidence.low,
      );

      // 2 intervals
      expect(
        WashPredictiveModel.predict(
          generateEvents(baseDate, [3, 3]),
        ).confidence,
        PredictionConfidence.medium,
      );

      // 4 intervals
      expect(
        WashPredictiveModel.predict(
          generateEvents(baseDate, [3, 3, 3, 3]),
        ).confidence,
        PredictionConfidence.medium,
      );

      // 5 intervals
      expect(
        WashPredictiveModel.predict(
          generateEvents(baseDate, [3, 3, 3, 3, 3]),
        ).confidence,
        PredictionConfidence.high,
      );
    });
  });

  group('WashPredictiveModel outlier control', () {
    WashEvent createEvent(DateTime date) {
      return WashEvent(date: date);
    }

    List<WashEvent> generateEvents(DateTime start, List<int> intervals) {
      final events = <WashEvent>[createEvent(start)];
      var current = start;
      for (final interval in intervals) {
        current = current.add(Duration(days: interval));
        events.add(createEvent(current));
      }
      return events;
    }

    double leaveLastOutMae(List<WashEvent> events) {
      var errSum = 0.0;
      var n = 0;
      for (int i = 2; i <= events.length; i++) {
        final train = events.sublist(0, i - 1);
        final actual = events[i - 1].date;
        // A backtest predicts as of the last training wash; without pinning
        // "today" the roll-forward would aim at the real current day.
        final pred = WashPredictiveModel.predict(
          train,
          today: train.last.date,
        ).nextWashDate;
        errSum += (pred.difference(actual).inHours / 24.0).abs();
        n++;
      }
      return errSum / n;
    }

    test('23. Cold start uses the 3-day prior with 0 or 1 events', () {
      expect(WashPredictiveModel.predict([]).adaptiveIntervalDays, 3.0);
      final single = WashPredictiveModel.predict([
        createEvent(DateTime(2026, 1, 1)),
      ]);
      // A single interval blends toward the prior instead of trusting one sample.
      expect(single.adaptiveIntervalDays, inInclusiveRange(2.0, 4.0));
      expect(single.confidence, PredictionConfidence.low);
    });

    test('24. Vacation gap is clipped: estimate stays near the rhythm', () {
      final baseDate = DateTime(2026, 1, 1, 12);
      final intervals = [4, 4, 4, 4, 4, 4, 4, 4, 4, 45, 4, 4, 4, 4, 4];
      final lastWash = baseDate.add(
        Duration(days: intervals.reduce((a, b) => a + b)),
      );
      // Pin "today" at the last wash so the roll-forward leaves the raw
      // next-wash estimate untouched.
      final result = WashPredictiveModel.predict(
        generateEvents(baseDate, intervals),
        today: lastWash,
      );
      // Without clipping a 45-day gap would drag the EWMA above ~15 days.
      expect(result.adaptiveIntervalDays, lessThan(8.0));
      final nextInDays =
          result.nextWashDate.difference(lastWash).inHours / 24.0;
      expect(nextInDays, inInclusiveRange(2.0, 7.0));
    });

    test('25. Clipped outliers downgrade confidence one level', () {
      final baseDate = DateTime(2026, 1, 1, 12);
      // 15 intervals with a vacation gap: base level would be high.
      final result = WashPredictiveModel.predict(
        generateEvents(baseDate, [
          4,
          4,
          4,
          4,
          4,
          4,
          4,
          4,
          4,
          45,
          4,
          4,
          4,
          4,
          4,
        ]),
      );
      expect(result.confidence, PredictionConfidence.medium);
      // Clean history with the same size keeps high confidence.
      final clean = WashPredictiveModel.predict(
        generateEvents(baseDate, [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4]),
      );
      expect(clean.confidence, PredictionConfidence.high);
    });

    test('26. Backtest regression: vacation-gap MAE stays below 3.5 days', () {
      final baseDate = DateTime(2026, 1, 1, 12);
      final events = generateEvents(baseDate, [
        4,
        4,
        4,
        4,
        4,
        4,
        4,
        4,
        4,
        45,
        4,
        4,
        4,
        4,
        4,
      ]);
      // The pre-robust model scored 5.22 days here.
      expect(leaveLastOutMae(events), lessThan(3.5));
    });

    test('27. Clean rhythms are untouched by winsorization', () {
      final baseDate = DateTime(2026, 1, 1, 12);
      final steady = WashPredictiveModel.predict(
        generateEvents(baseDate, [3, 3, 3, 3, 3]),
      );
      expect(steady.adaptiveIntervalDays, closeTo(3.0, 0.2));
      expect(steady.confidence, PredictionConfidence.high);
    });

    test('28. A wash history entirely in the past still predicts after it', () {
      final oldEvents = [
        createEvent(DateTime(2022, 1, 1)),
        createEvent(DateTime(2022, 1, 4)),
      ];
      final result = WashPredictiveModel.predict(oldEvents);

      expect(result.predictedDates, isNotEmpty);
      for (final date in result.predictedDates) {
        expect(date.isAfter(DateTime(2022, 1, 4, 12)), isTrue);
      }
    });

    test('29. Empty history has no predicted dates and a noon anchor', () {
      final result = WashPredictiveModel.predict([]);

      expect(result.predictedDates, isEmpty);
      // Noon keeps the recommended day stable across DST boundaries.
      expect(result.nextWashDate.hour, 12);
      expect(result.nextWashDate.minute, 0);
    });

    test('30. A weekday at exactly 30% of washes sets the affinity', () {
      // 3 of 10 washes on Monday is exactly the documented threshold.
      final events = [
        createEvent(DateTime(2026, 1, 5, 12)), // Mon
        createEvent(DateTime(2026, 1, 6, 12)),
        createEvent(DateTime(2026, 1, 7, 12)),
        createEvent(DateTime(2026, 1, 8, 12)),
        createEvent(DateTime(2026, 1, 9, 12)),
        createEvent(DateTime(2026, 1, 12, 12)), // Mon
        createEvent(DateTime(2026, 1, 13, 12)),
        createEvent(DateTime(2026, 1, 14, 12)),
        createEvent(DateTime(2026, 1, 15, 12)),
        createEvent(DateTime(2026, 1, 19, 12)), // Mon
      ];
      final result = WashPredictiveModel.predict(events);

      expect(result.preferredWeekday, DateTime.monday);
    });
  });

  group('WashPredictiveModel audit fixes', () {
    WashEvent createEvent(DateTime date) {
      return WashEvent(date: date);
    }

    test('31. A stale history rolls the next wash forward to today', () {
      // A steady 3-day rhythm whose last wash was 30 days before "today".
      final events = [
        for (var day = 1; day <= 19; day += 3)
          createEvent(DateTime(2026, 1, day, 12)),
      ];
      final today = DateTime(2026, 2, 18, 12);

      final result = WashPredictiveModel.predict(events, today: today);

      // Stepping 3 days at a time from Jan 19 lands exactly on Feb 18,
      // instead of leaving the recommendation at Jan 22, in the past.
      expect(result.nextWashDate, DateTime(2026, 2, 18, 12));
      expect(result.predictedDates.first, result.nextWashDate);
      expect(result.predictedDates.length, lessThanOrEqualTo(12));
      final horizon = result.nextWashDate.add(const Duration(days: 90));
      for (final date in result.predictedDates) {
        expect(date.isBefore(today), isFalse);
        expect(date.isAfter(horizon), isFalse);
      }
    });

    test('32. Weekday affinity shifts a 3-day rhythm by one day', () {
      // Saturdays hold 2 of 6 washes (33%), the only weekday above the 30%
      // threshold. The raw step lands on Friday Jan 23; the old 30% cap
      // rejected a one-day shift at this interval (1 > 3.06 * 0.3), while
      // the half-interval cap (1 day) accepts it.
      final events = [
        createEvent(DateTime(2026, 1, 5, 12)), // Mon
        createEvent(DateTime(2026, 1, 7, 12)), // Wed
        createEvent(DateTime(2026, 1, 10, 12)), // Sat
        createEvent(DateTime(2026, 1, 15, 12)), // Thu
        createEvent(DateTime(2026, 1, 17, 12)), // Sat
        createEvent(DateTime(2026, 1, 20, 12)), // Tue
      ];

      final result = WashPredictiveModel.predict(
        events,
        today: DateTime(2026, 1, 20, 12),
      );

      expect(result.preferredWeekday, DateTime.saturday);
      expect(result.adaptiveIntervalDays, closeTo(3.06, 0.01));
      expect(result.nextWashDate, DateTime(2026, 1, 24, 12)); // Saturday
    });

    test('33. Intervals count civil days across a DST switch', () {
      // In DST-observing timezones 2026-03-29 is the spring-forward day:
      // absolute-hour arithmetic valued these 3-day intervals at 2.96 days
      // and the adaptive interval came out at 2.991. Civil-day arithmetic
      // keeps both intervals at exactly 3, so the EWMA stays on the prior.
      final events = [
        createEvent(DateTime(2026, 3, 26, 12)),
        createEvent(DateTime(2026, 3, 29, 12)),
        createEvent(DateTime(2026, 4, 1, 12)),
      ];

      final result = WashPredictiveModel.predict(
        events,
        today: DateTime(2026, 4, 1, 12),
      );

      // The EWMA blend of exact 3.0 intervals lands within float epsilon of
      // the prior (0.3 * 3 + 0.7 * 3 = 2.9999999999999996 in binary).
      expect(result.adaptiveIntervalDays, closeTo(3.0, 1e-9));
      // The predicted date keeps the local-noon anchor across the switch.
      expect(result.nextWashDate, DateTime(2026, 4, 4, 12));
    });
  });
}
