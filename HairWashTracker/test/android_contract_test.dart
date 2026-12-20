import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Contract tests for facts that live outside the Dart code — the Android
// manifest, the Gradle build and the release pipeline — but decide two
// promises of the app: its data never leaves through Auto Backup, and the
// release smoke test installs the app by its exact identity.
void main() {
  group('Android and release contract', () {
    test('manifest disables Android Auto Backup', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(manifest, contains('android:allowBackup="false"'));
    });

    test('application identity is com.marodriguezd.hairwashtracker', () {
      const id = 'com.marodriguezd.hairwashtracker';
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle, contains('namespace = "$id"'));
      expect(gradle, contains('applicationId = "$id"'));
      final workflow = File('../.github/workflows/build-release.yml')
          .readAsStringSync();
      expect(workflow, contains('APP_ID: $id'));
      final smoke = File('../.github/scripts/release-smoke.sh')
          .readAsStringSync();
      expect(smoke, contains('APP_ID="$id"'));
    });

    test('widget layout fits the provider minimum height', () {
      // A vertical LinearLayout that overflows takes the missing height
      // out of its last child. In the widget that child is the wash
      // button: on the owner's launcher (about 131dp for two rows) the
      // original metrics needed about 154dp, the button was squeezed to
      // exactly its vertical padding, and its label painted in a
      // zero-height strip — an empty pill, verified on device on
      // 18 December 2026. The budget below models each text row at a
      // conservative 1.2 line factor and holds the column to the
      // minimum height the provider declares.
      double dpOf(String tag, String name) {
        final match = RegExp('android:$name="(\\d+(?:\\.\\d+)?)dp"')
            .firstMatch(tag);
        return match == null ? 0 : double.parse(match.group(1)!);
      }

      double spOf(String tag) {
        final match = RegExp('android:textSize="(\\d+(?:\\.\\d+)?)sp"')
            .firstMatch(tag);
        return match == null ? 0 : double.parse(match.group(1)!);
      }

      final info = File(
        'android/app/src/main/res/xml/hair_wash_widget_info.xml',
      ).readAsStringSync();
      final minHeight = dpOf(info, 'minHeight');
      expect(minHeight, greaterThan(0));

      final layout = File(
        'android/app/src/main/res/layout/hair_wash_widget.xml',
      ).readAsStringSync();
      final tags = RegExp(
        '<(LinearLayout|TextView)\\b[^>]*>',
        dotAll: true,
      ).allMatches(layout).map((m) => m.group(0)!).toList();

      var budget = 0.0;
      for (final tag in tags) {
        final verticalPadding = tag.contains('android:paddingVertical')
            ? dpOf(tag, 'paddingVertical') * 2
            : dpOf(tag, 'padding') * 2;
        budget += dpOf(tag, 'layout_marginTop');
        budget += verticalPadding;
        budget += spOf(tag) * 1.2;
      }
      expect(
        budget,
        lessThanOrEqualTo(minHeight),
        reason: 'widget column needs ${budget}dp of ${minHeight}dp',
      );
    });

    test('no hardcoded colors in the UI layer', () {
      // The four seed colors live in core/theme/app_theme.dart by design;
      // widgets read Theme.of(context).colorScheme so that dynamic color
      // and contrast modes keep working. The UI layer is lib/features
      // (pages and feature widgets) plus lib/core/widgets (shared
      // widgets); lib/core/theme is the seed colors' home, exempt by
      // the same design.
      for (final root in ['lib/features', 'lib/core/widgets']) {
        for (final entity in Directory(root).listSync(recursive: true)) {
          if (entity is File && entity.path.endsWith('.dart')) {
            expect(
              entity.readAsStringSync(),
              isNot(contains('Color(0x')),
              reason: entity.path,
            );
          }
        }
      }
    });
  });
}
