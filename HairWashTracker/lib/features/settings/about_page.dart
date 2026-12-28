import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/frosted_navigation_bar.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/haptics.dart';

/// The fleet-standard "About · Licenses" screen: the app's origin and
/// GPL-3.0 statement, followed by the full license texts bundled in
/// the app's own assets (the GPL itself and the SIL Open Font License
/// of the bundled Syne typeface) and the framework's license page for
/// every included package. Everything is read from the app bundle, so
/// the screen works fully offline — the same pattern EverTranslator
/// ships, adapted to Flutter.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  /// The bundled GPL-3.0 text: a byte-identical copy of the
  /// repository's LICENSE, kept identical by a contract test, so the
  /// license the app presents can never drift from the license the
  /// code is actually distributed under.
  static const String appLicenseAsset = 'assets/licenses/GPL-3.0.txt';

  /// The bundled Syne license: the OFL text that already ships next
  /// to the font files it covers.
  static const String fontLicenseAsset = 'assets/fonts/OFL.txt';

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.aboutTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.contentMaxWidth),
          child: ListView(
            padding: pageListPadding(embed: false),
            children: [
              Text(strings.appTitle, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(strings.aboutOrigin, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 32),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(strings.aboutAppLicense),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Haptics.selectionHaptic();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LicenseTextPage(
                        title: 'GNU General Public License v3.0',
                        assetPath: appLicenseAsset,
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.font_download_outlined),
                title: Text(strings.aboutFontsTitle),
                subtitle: const Text('Syne — SIL Open Font License 1.1'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Haptics.selectionHaptic();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => LicenseTextPage(
                        title: strings.aboutFontsTitle,
                        assetPath: fontLicenseAsset,
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(strings.aboutThirdParty),
                subtitle: Text(strings.aboutThirdPartyDesc),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Haptics.selectionHaptic();
                  // The framework's license page renders every entry
                  // the license registry collected from the included
                  // packages, so third-party attribution stays complete
                  // by construction instead of by a hand-kept list.
                  showLicensePage(
                    context: context,
                    applicationName: strings.appTitle,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A full license text read from the app bundle: the texts are long
/// (the GPL runs to hundreds of lines), so they get their own scrollable
/// page with selectable text instead of a wall inside the About screen.
///
/// The load is stateful on purpose: the future is created once in
/// initState, so a rebuild never re-reads the asset, and a failed load
/// lands on an explicit error message instead of an endless spinner
/// (fresh-critic finding, 28 Dec 2026).
class LicenseTextPage extends StatefulWidget {
  final String title;
  final String assetPath;

  const LicenseTextPage({
    super.key,
    required this.title,
    required this.assetPath,
  });

  @override
  State<LicenseTextPage> createState() => _LicenseTextPageState();
}

class _LicenseTextPageState extends State<LicenseTextPage> {
  late final Future<String> _text = rootBundle.loadString(widget.assetPath);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<String>(
        future: _text,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: pageListPadding(embed: false),
                child: Text(strings.aboutLoadError),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.contentMaxWidth,
              ),
              child: SingleChildScrollView(
                padding: pageListPadding(embed: false),
                child: SelectableText(
                  snapshot.data!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
