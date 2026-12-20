import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/app_view_model.dart';

/// Reads the localized string for [key] through the [AppViewModel]
/// above [context], falling back to [fallback] when there is none —
/// bare widget tests render some widgets without a view model, and
/// those must still show sensible (English) text instead of throwing.
/// Shared by the widgets that render outside the view model's usual
/// reach (audit finding C6).
String localizedOrFallback(BuildContext context, String key, String fallback) {
  try {
    return Provider.of<AppViewModel>(context, listen: false).tr(key);
  } catch (_) {
    return fallback;
  }
}
