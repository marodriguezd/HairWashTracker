import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations_generated.dart';
import '../../utils/haptics.dart';
import 'localized_text.dart';

class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String content;
  final VoidCallback onConfirm;
  final String? confirmText;
  final String? cancelText;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.content,
    required this.onConfirm,
    this.confirmText,
    this.cancelText,
  });

  /// Localized label via [localizedOrFallback]; an explicit [override]
  /// always wins. Defaults stay English-only so the dialog never
  /// renders blank.
  String _label(
    BuildContext context,
    String Function(AppLocalizationsGenerated strings) select,
    String? override,
    String fallback,
  ) {
    if (override != null) return override;
    return localizedOrFallback(context, select, fallback);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () {
            Haptics.lightHaptic();
            Navigator.of(context).pop();
          },
          child: Text(
            _label(context, (s) => s.dlgCancel, cancelText, 'Cancel'),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () {
            Haptics.errorHaptic();
            Navigator.of(context).pop();
            onConfirm();
          },
          child: Text(
            _label(context, (s) => s.dlgDelete, confirmText, 'Delete'),
          ),
        ),
      ],
    );
  }
}
