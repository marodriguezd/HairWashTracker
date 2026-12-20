import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';

/// Guards the ARB extraction (piece L0 of the gen-l10n migration): until
/// the generated localizations replace the hand-written catalogue, the
/// two sources must agree exactly, so this test pins every ARB value to
/// the catalogue value it was extracted from. Once the catalogue is
/// retired (piece L3) this test goes with it.
void main() {
  group('ARB files mirror the hand-written catalogue', () {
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

    test('the English ARB defines exactly the catalogue key set', () {
      final arb = loadArb('en');
      expect(arb.keys.toSet(), equals(AppLocalizations.keys));
    });

    test('every locale ARB matches the catalogue key for key, value for '
        'value', () {
      for (final code in AppLocalizations.supportedCodes) {
        final arb = loadArb(code);
        // stringFor() falls back to English, so compare the raw key sets
        // first: a key missing from one ARB would otherwise be masked.
        expect(
          arb.keys.toSet(),
          equals(AppLocalizations.keysFor(code)),
          reason: code,
        );
        for (final key in arb.keys) {
          expect(
            arb[key],
            equals(AppLocalizations.stringFor(code, key)),
            reason: '$code:$key',
          );
        }
      }
    });
  });
}
