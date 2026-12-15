import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_controller.dart';

/// Reads the localized string for [key] through the [AppController]
/// above [context], falling back to [fallback] when there is none —
/// bare widget tests render some widgets without a controller, and
/// those must still show sensible (English) text instead of throwing.
/// Shared by the widgets that render outside the controller's usual
/// reach (audit finding C6).
String localizedOrFallback(BuildContext context, String key, String fallback) {
  try {
    return Provider.of<AppController>(context, listen: false).tr(key);
  } catch (_) {
    return fallback;
  }
}
