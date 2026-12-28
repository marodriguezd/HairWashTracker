import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hair_wash_tracker/features/settings/about_page.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';

/// The About · Licenses screen's contract (fleet standard, built
/// 28 Dec 2026 on the EverTranslator pattern): the license texts the
/// screen presents are the ones bundled in the app's own assets, the
/// bundled GPL is byte-identical to the repository LICENSE it claims
/// to present, and the origin statement and entries render localized.
void main() {
  group('bundled license texts', () {
    test('the GPL asset is byte-identical to the repository LICENSE', () {
      final bundled = File('assets/licenses/GPL-3.0.txt').readAsBytesSync();
      final license = File('../LICENSE').readAsBytesSync();
      expect(bundled, equals(license));
    });

    test('the font asset is the Syne OFL 1.1 text', () {
      final ofl = File('assets/fonts/OFL.txt').readAsStringSync();
      expect(ofl, contains('SIL OPEN FONT LICENSE Version 1.1'));
      expect(ofl, contains('Syne'));
    });

    test('pubspec ships the licenses directory as an asset', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- assets/licenses/'));
    });
  });

  group('AboutPage', () {
    Future<void> pumpAbout(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AboutPage(),
        ),
      );
      await tester.pump();
    }

    testWidgets('renders the origin statement and the three entries', (
      tester,
    ) async {
      await pumpAbout(tester);
      expect(find.text('Acerca de · Licencias'), findsWidgets);
      expect(find.textContaining('app original de Miguel'), findsOneWidget);
      expect(find.text('Licencia de la app (GPL-3.0)'), findsOneWidget);
      expect(find.text('Tipografías incluidas'), findsOneWidget);
      expect(find.text('Licencias de terceros'), findsOneWidget);
    });

    testWidgets('the GPL entry opens the full bundled GPL text', (
      tester,
    ) async {
      await pumpAbout(tester);
      await tester.tap(find.text('Licencia de la app (GPL-3.0)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(LicenseTextPage), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SelectableText &&
              (widget.data ?? '').contains('GNU GENERAL PUBLIC LICENSE') &&
              (widget.data ?? '').contains('END OF TERMS AND CONDITIONS'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the third-party entry opens the framework license page', (
      tester,
    ) async {
      await pumpAbout(tester);
      await tester.tap(find.text('Licencias de terceros'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(LicensePage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the fonts entry opens the bundled OFL text', (tester) async {
      await pumpAbout(tester);
      await tester.tap(find.text('Tipografías incluidas'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(LicenseTextPage), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SelectableText &&
              (widget.data ?? '').contains('SIL OPEN FONT LICENSE'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
