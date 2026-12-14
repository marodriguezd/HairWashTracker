import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/app_controller.dart';
import '../../utils/app_theme.dart';
import '../../utils/haptics.dart';
import 'confirmation_dialog.dart';

/// Editor for a single calendar day: mark it as a wash and attach the note
/// and products for that wash.
///
/// Opened by long-pressing a day, separate from the tap-to-toggle path so
/// that recording details never risks flipping a wash by accident.
class WashDayEditorSheet extends StatefulWidget {
  final DateTime day;

  const WashDayEditorSheet({super.key, required this.day});

  static Future<void> show(BuildContext context, DateTime day) {
    Haptics.mediumHaptic();
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusDialog),
        ),
      ),
      builder: (_) => WashDayEditorSheet(day: day),
    );
  }

  @override
  State<WashDayEditorSheet> createState() => _WashDayEditorSheetState();
}

class _WashDayEditorSheetState extends State<WashDayEditorSheet> {
  late final TextEditingController _noteController;
  late final TextEditingController _productsController;
  late bool _isWash;

  @override
  void initState() {
    super.initState();
    final controller = context.read<AppController>();
    _isWash = controller.isWashDay(widget.day);
    final events = controller.getEventsForDay(widget.day);
    final event = events.isEmpty ? null : events.first;
    _noteController = TextEditingController(text: event?.note ?? '');
    _productsController = TextEditingController(
      text: event?.products.join(', ') ?? '',
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    _productsController.dispose();
    super.dispose();
  }

  /// Splits the products field the way the hint promises: commas separate,
  /// blanks drop out and a repeated product keeps only its first mention.
  static List<String> _parseProducts(String raw) {
    final seen = <String>{};
    return [
      for (final part in raw.split(','))
        if (part.trim().isNotEmpty && seen.add(part.trim())) part.trim(),
    ];
  }

  void _markAsWash(AppController controller) {
    Haptics.selectionHaptic();
    controller.toggleWashDay(widget.day);
    setState(() => _isWash = true);
  }

  void _save(AppController controller) {
    controller.setWashDetails(
      widget.day,
      note: _noteController.text,
      products: _parseProducts(_productsController.text),
    );
    Haptics.successHaptic();
    Navigator.of(context).pop();
  }

  void _removeWash(AppController controller) {
    final navigator = Navigator.of(context);
    showDialog<void>(
      context: context,
      builder: (_) => ConfirmationDialog(
        title: controller.tr('dayRemoveWash'),
        content: controller.tr('dayRemoveWashMsg'),
        confirmText: controller.tr('dayRemoveWash'),
        onConfirm: () {
          controller.toggleWashDay(widget.day);
          navigator.pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final controller = context.watch<AppController>();
    // The wash can disappear under the sheet (e.g. toggled from elsewhere);
    // trust the controller over the copy captured when the sheet opened.
    final isWash = _isWash && controller.isWashDay(widget.day);
    final title = DateFormat.yMMMMEEEEd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(widget.day);

    return SafeArea(
      child: Padding(
        // The keyboard would cover the fields and the save button without
        // lifting the sheet by the bottom inset.
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 8,
          bottom: 16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              if (!isWash)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: () => _markAsWash(controller),
                    child: Text(controller.tr('dayMarkWash')),
                  ),
                )
              else ...[
                TextField(
                  controller: _noteController,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: controller.tr('dayNote'),
                    hintText: controller.tr('dayNoteHint'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _productsController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: controller.tr('dayProducts'),
                    hintText: controller.tr('dayProductsHint'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => _removeWash(controller),
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.error,
                      ),
                      child: Text(controller.tr('dayRemoveWash')),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () => _save(controller),
                      child: Text(controller.tr('daySave')),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
