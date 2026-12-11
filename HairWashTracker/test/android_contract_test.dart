import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Contract tests for facts that live outside the Dart code — the Android
// manifest, the Gradle build and the release pipeline — but decide two
// promises of the app: its data never leaves through Auto Backup, and the
// release smoke test installs the app by its exact identity.
void main() {
  group('Android and release contract', () {
    test('manifest disables Android Auto Backup', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(manifest, contains('android:allowBackup="false"'));
    });

    test('application identity is com.marodriguezd.hairwashtracker', () {
      const id = 'com.marodriguezd.hairwashtracker';
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle, contains('namespace = "$id"'));
      expect(gradle, contains('applicationId = "$id"'));
      final workflow = File(
        '../.github/workflows/build-release.yml',
      ).readAsStringSync();
      expect(workflow, contains('APP_ID: $id'));
      final smoke = File(
        '../.github/scripts/release-smoke.sh',
      ).readAsStringSync();
      expect(smoke, contains('APP_ID="$id"'));
    });

    test('no hardcoded colors in the UI layer', () {
      // The four seed colors live in utils/app_theme.dart by design;
      // widgets read Theme.of(context).colorScheme so that dynamic color
      // and contrast modes keep working.
      for (final entity in Directory('lib/ui').listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.dart')) {
          expect(
            entity.readAsStringSync(),
            isNot(contains('Color(0x')),
            reason: entity.path,
          );
        }
      }
    });
  });
}
