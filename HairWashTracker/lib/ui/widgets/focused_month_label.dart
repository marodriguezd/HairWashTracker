import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../providers/app_controller.dart';

/// Label for the wash count of the month the calendar is focused on.
///
/// The count follows the focused month as the user navigates, so when that
/// month is not the current one the label names it instead of claiming
/// "this month" for a number that belongs to another month. The year joins
/// the name only when it differs, where a bare month name would be
/// ambiguous. Month names come from intl, so the label follows the active
/// UI language like every other string.
String focusedMonthLabel(
  BuildContext context,
  AppController controller,
  String currentMonthLabel,
) {
  final focused = controller.focusedDay;
  final now = DateTime.now();
  if (focused.year == now.year && focused.month == now.month) {
    return currentMonthLabel;
  }
  final tag = Localizations.localeOf(context).toLanguageTag();
  final name = focused.year == now.year
      ? DateFormat.MMMM(tag).format(focused)
      : DateFormat.yMMMM(tag).format(focused);
  // Several locales give month names in lowercase (diciembre, mars…);
  // as a standalone label the name is capitalized.
  return name.isEmpty ? name : '${name[0].toUpperCase()}${name.substring(1)}';
}
