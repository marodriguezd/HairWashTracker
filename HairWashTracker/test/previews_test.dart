import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hair_wash_tracker/core/widgets/confirmation_dialog.dart';
import 'package:hair_wash_tracker/features/home/home_page.dart';
import 'package:hair_wash_tracker/features/home/wash_day_editor_sheet.dart';
import 'package:hair_wash_tracker/features/settings/about_page.dart';
import 'package:hair_wash_tracker/features/settings/data_management_sheet.dart';
import 'package:hair_wash_tracker/features/settings/settings_page.dart';
import 'package:hair_wash_tracker/features/stats/stats_page.dart';
import 'package:hair_wash_tracker/previews/app_previews.dart';

/// The preview catalogue's safety net: every @Preview builder in
/// lib/previews must render its screen without errors, so the
/// catalogue can never rot silently between design sessions. The
/// fakes behind the previews complete in microtasks, so a few
/// bounded pumps settle them; pumpAndSettle is avoided on purpose
/// (the shell's frosted bar animates).
///
/// There are deliberately no pixel goldens: the app bundles only
/// its display face (Syne) and keeps body text in the platform
/// sans, which in tests is the Ahem test font — its box-wide
/// glyphs overflow rows at phone widths that fit easily on a real
/// device, so a golden would pin test-font metrics, not the app's
/// rendering. The previews themselves are viewed in the Widget
/// Previewer, which uses real fonts. If a body font is ever
/// bundled, goldens become honest and can be added then.
void main() {
  Future<void> pumpPreview(WidgetTester tester, Widget preview) async {
    await tester.pumpWidget(preview);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
  }

  testWidgets('home preview renders the shell with history', (tester) async {
    await pumpPreview(tester, homeWithHistoryPreview());
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('home light preview renders the shell', (tester) async {
    await pumpPreview(tester, homeWithHistoryLightPreview());
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('home empty preview renders the shell', (tester) async {
    await pumpPreview(tester, homeEmptyPreview());
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('stats preview renders the stats tab', (tester) async {
    await pumpPreview(tester, statsPreview());
    expect(find.byType(StatsPage), findsOneWidget);
  });

  testWidgets('settings preview renders the settings tab', (tester) async {
    await pumpPreview(tester, settingsPreview());
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('settings light preview renders the settings tab', (
    tester,
  ) async {
    await pumpPreview(tester, settingsLightPreview());
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('wide preview renders the shell in its rail layout', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.reset);
    await pumpPreview(tester, homeWidePreview());
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('stats empty preview renders the stats tab', (tester) async {
    await pumpPreview(tester, statsEmptyPreview());
    expect(find.byType(StatsPage), findsOneWidget);
  });

  testWidgets('settings reminders-on preview renders the settings tab', (
    tester,
  ) async {
    await pumpPreview(tester, settingsRemindersOnPreview());
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('about preview renders the licenses screen', (tester) async {
    await pumpPreview(tester, aboutPreview());
    expect(find.byType(AboutPage), findsOneWidget);
  });

  testWidgets('about GPL preview renders the license text page', (
    tester,
  ) async {
    await pumpPreview(tester, aboutLicenseTextPreview());
    expect(find.byType(LicenseTextPage), findsOneWidget);
  });

  testWidgets('day editor preview renders an existing wash', (tester) async {
    await pumpPreview(tester, dayEditorExistingPreview());
    expect(find.byType(WashDayEditorSheet), findsOneWidget);
  });

  testWidgets('day editor preview renders a new wash', (tester) async {
    await pumpPreview(tester, dayEditorNewPreview());
    expect(find.byType(WashDayEditorSheet), findsOneWidget);
  });

  testWidgets('data management preview renders the sheet', (tester) async {
    await pumpPreview(tester, dataManagementPreview());
    expect(find.byType(DataManagementSheet), findsOneWidget);
  });

  testWidgets('clear-data dialog preview renders the dialog', (tester) async {
    await pumpPreview(tester, clearDataDialogPreview());
    expect(find.byType(ConfirmationDialog), findsOneWidget);
  });
}
