import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/l10n/app_language.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';
import 'package:hair_wash_tracker/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guards the localization source of truth after the ARB migration
/// (lane L): the six ARB files are the strings, the generated
/// `AppLocalizations` class is how the app reads them, and
/// `AppLanguage` (app_language.dart) is the locale identity. The
/// hand-written catalogue these tests used to exercise is retired;
/// its parity checks survive here, repointed at the ARB data and the
/// generated lookup.
void main() {
  group('AppLocalizations', () {
    // Flutter runs tests with the package root as working directory, so
    // the ARB sources sit at a stable relative path.
    Map<String, String> loadArb(String code) {
      final file = File('lib/l10n/app_$code.arb');
      final decoded = jsonDecode(file.readAsStringSync());
      return {
        for (final entry in (decoded as Map<String, dynamic>).entries)
          // Keys starting with '@' are ARB metadata (@@locale, @key
          // descriptions), not user-visible strings.
          if (!entry.key.startsWith('@')) entry.key: entry.value as String,
      };
    }

    test('exactly six supported languages: en, es, de, fr, it, zh', () {
      expect(
        AppLanguage.supportedCodes,
        containsAll(['en', 'es', 'de', 'fr', 'it', 'zh']),
      );
      expect(AppLanguage.supportedCodes, hasLength(6));
      expect(AppLanguage.supported, hasLength(6));
      expect(
        AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
        equals(AppLanguage.supportedCodes.toSet()),
      );
    });

    test('every language defines exactly the English key set', () {
      final base = loadArb('en');
      expect(base, isNotEmpty);
      // The generated lookup has no silent fallback, so only a raw key
      // comparison can detect a translation that was never added.
      for (final code in AppLanguage.supportedCodes) {
        expect(
          loadArb(code).keys.toSet(),
          equals(base.keys.toSet()),
          reason: code,
        );
      }
    });

    test('no blank values and no untranslated English copies left blank', () {
      final base = loadArb('en');
      for (final code in AppLanguage.supportedCodes) {
        final arb = loadArb(code);
        for (final key in base.keys) {
          final value = arb[key]!;
          expect(value.trim(), isNotEmpty, reason: '$code:$key');
          expect(value, isNot(equals(key)), reason: '$code:$key');
        }
      }
    });

    test('no language leaves an unfilled placeholder in a rendered string', () {
      // A few strings are parameterized templates: the generated getters
      // substitute '{days}' before rendering, and the widget templates
      // are substituted by the widget sync (in Dart) and by the Android
      // widget provider. Each template must carry exactly that marker;
      // every other value would reach the user verbatim if it contained
      // a brace.
      const parameterized = {
        'statsDueInDays',
        'statsTreatedDaysAgo',
        'widgetDaysAgo',
        'widgetInDays',
      };
      final base = loadArb('en');
      for (final code in AppLanguage.supportedCodes) {
        final arb = loadArb(code);
        for (final key in base.keys) {
          final value = arb[key]!;
          if (parameterized.contains(key)) {
            expect(value, contains('{days}'), reason: '$code:$key');
            expect(
              value.replaceAll('{days}', '5'),
              isNot(contains('{')),
              reason: '$code:$key',
            );
          } else {
            expect(value, isNot(contains('{')), reason: '$code:$key');
          }
        }
      }
    });

    test('navigation labels are translated in every language', () {
      // A short English label can hide behind a missing translation:
      // assert each tab explicitly, through the generated lookup, so
      // "Stats" cannot leak back into a localised UI.
      expect(
        lookupAppLocalizations(const Locale('es')).navStats,
        'Estadísticas',
      );
      expect(
        lookupAppLocalizations(const Locale('de')).navStats,
        'Statistiken',
      );
      expect(
        lookupAppLocalizations(const Locale('fr')).navStats,
        'Statistiques',
      );
      expect(
        lookupAppLocalizations(const Locale('it')).navStats,
        'Statistiche',
      );
      expect(lookupAppLocalizations(const Locale('zh')).navStats, '统计');
    });

    test('representative values are genuinely translated', () {
      expect(
        lookupAppLocalizations(const Locale('es')).navCalendar,
        'Calendario',
      );
      expect(
        lookupAppLocalizations(const Locale('de')).navCalendar,
        'Kalender',
      );
      expect(
        lookupAppLocalizations(const Locale('fr')).navCalendar,
        'Calendrier',
      );
      expect(
        lookupAppLocalizations(const Locale('it')).navCalendar,
        'Calendario',
      );
      expect(lookupAppLocalizations(const Locale('zh')).navCalendar, '日历');
      expect(lookupAppLocalizations(const Locale('fr')).dlgCancel, 'Annuler');
      expect(lookupAppLocalizations(const Locale('zh')).dlgCancel, '取消');
    });

    test('unknown language resolves to English', () {
      // The retired catalogue fell back to English silently; the
      // generated lookup has no fallback by design, so resolution is
      // where an unknown language must land on English — the app shell
      // normalizes through exactly these helpers.
      expect(AppLanguage.isSupported('pt'), isFalse);
      expect(AppLanguage.isSupported('xx'), isFalse);
      expect(AppLanguage.systemDefaultCode('pt'), 'en');
      expect(AppLanguage.systemDefaultCode('xx'), 'en');
    });

    test(
      'systemDefaultCode maps OS locales, Traditional Chinese to English',
      () {
        expect(AppLanguage.systemDefaultCode('en'), 'en');
        expect(AppLanguage.systemDefaultCode('es'), 'es');
        expect(AppLanguage.systemDefaultCode('de'), 'de');
        expect(AppLanguage.systemDefaultCode('fr'), 'fr');
        expect(AppLanguage.systemDefaultCode('it'), 'it');
        expect(AppLanguage.systemDefaultCode('zh'), 'zh');
        expect(AppLanguage.systemDefaultCode('zh', 'Hant'), 'en');
        expect(AppLanguage.systemDefaultCode('zh', null, 'TW'), 'en');
        expect(AppLanguage.systemDefaultCode('pt'), 'en');
        expect(AppLanguage.systemDefaultCode('ja'), 'en');
        expect(AppLanguage.systemDefaultCode(null), 'en');
      },
    );

    testWidgets('non-English locale has Material localizations', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'app_language': 'es'});

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // MaterialApp must ship global delegates: without them AppBar and the
      // navigation shell throw "No MaterialLocalizations found" once the
      // locale is anything but English.
      expect(tester.takeException(), isNull);
      expect(find.text('Calendario'), findsOneWidget);
      // The calendar formats dates with intl, so it must follow the locale too.
      expect(find.text('lun'), findsOneWidget);
    });
  });
}
