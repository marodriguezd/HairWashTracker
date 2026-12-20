import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations_generated.dart';

/// Resolves a localized string through the generated localizations
/// above [context], falling back to [fallback] when there are none —
/// bare widget tests render some widgets without the localization
/// delegates, and those must still show sensible (English) text
/// instead of throwing. Shared by the widgets that render outside the
/// pages' usual reach (audit finding C6).
///
/// The string is chosen by [select], a typed getter on the generated
/// class, so every key this helper can produce is a compile-time
/// reference rather than a stringly-typed lookup.
String localizedOrFallback(
  BuildContext context,
  String Function(AppLocalizationsGenerated strings) select,
  String fallback,
) {
  final strings = AppLocalizationsGenerated.of(context);
  if (strings == null) return fallback;
  return select(strings);
}
