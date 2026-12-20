import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Guardrails for the style rules that used to be prose-only in
// AGENTS.md. Each scan runs over lib/ and fails on the first
// reintroduction, so the rules below are now machine-enforced:
// no shadow-based elevation, haptics only through the Haptics facade,
// no elastic/bounce motion curves, and no single-word layout-marker
// comments (// Bar, // Header, ...).
//
// Generated files are out of scope: their content is machine output that
// regeneration rewrites verbatim (the freezed banner is a single-word
// comment, for instance), so a style rule for hand-written code cannot
// bind them without forbidding the generators themselves.
bool _isGenerated(File file) {
  final path = file.path;
  return path.endsWith('.freezed.dart') ||
      path.endsWith('.g.dart') ||
      path.contains('app_localizations_generated');
}

void main() {
  group('style guardrails', () {
    final dartFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !_isGenerated(f))
        .toList();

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
