import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Guardrails for the style rules that used to be prose-only in
// AGENTS.md. Each scan runs over lib/ and fails on the first
// reintroduction, so the rules below are now machine-enforced:
// no shadow-based elevation, haptics only through the Haptics facade,
// no elastic/bounce motion curves, no capsule (stadium) shapes —
// clickables are exact squircles and capsules are reserved for unique
// visual elements — and no single-word layout-marker comments
// (// Bar, // Header, ...).
//
// Generated files are out of scope: their content is machine output that
// regeneration rewrites verbatim (the freezed banner is a single-word
// comment, for instance), so a style rule for hand-written code cannot
// bind them without forbidding the generators themselves.
bool _isGenerated(File file) {
  final path = file.path;
  if (path.endsWith('.freezed.dart') || path.endsWith('.g.dart')) {
    return true;
  }
  // The gen-l10n output in lib/l10n: the base class file and its
  // per-locale siblings. app_language.dart lives in the same folder but
  // is hand-written locale identity, so it stays in scope.
  final name = path.split('/').last;
  return name == 'app_localizations.dart' ||
      RegExp(r'^app_localizations_[a-z]{2}\.dart$').hasMatch(name);
}

void main() {
  group('style guardrails', () {
    final dartFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !_isGenerated(f))
        .toList();

    test('no StadiumBorder anywhere in lib', () {
      for (final file in dartFiles) {
        expect(
          file.readAsStringSync(),
          isNot(contains('StadiumBorder')),
          reason: file.path,
        );
      }
    });

    test('no BoxShadow anywhere in lib', () {
      for (final file in dartFiles) {
        expect(
          file.readAsStringSync(),
          isNot(contains('BoxShadow')),
          reason: file.path,
        );
      }
    });

    test('HapticFeedback is only used inside utils/haptics.dart', () {
      for (final file in dartFiles) {
        if (file.path.endsWith('utils/haptics.dart')) continue;
        expect(
          file.readAsStringSync(),
          isNot(contains('HapticFeedback.')),
          reason: file.path,
        );
      }
    });

    test('no elastic or bounce motion curves in lib', () {
      for (final file in dartFiles) {
        final source = file.readAsStringSync();
        for (final curve in [
          'elasticOut',
          'elasticIn',
          'bounceOut',
          'bounceIn',
        ]) {
          expect(
            source,
            isNot(contains(curve)),
            reason: '${file.path}: $curve',
          );
        }
      }
    });

    test('no single-word layout-marker comments in lib', () {
      final marker = RegExp(r'^\s*//\s*[A-Za-z]+\s*$');
      for (final file in dartFiles) {
        for (final line in file.readAsStringSync().split('\n')) {
          expect(marker.hasMatch(line), isFalse, reason: '${file.path}: $line');
        }
      }
    });
  });
}
