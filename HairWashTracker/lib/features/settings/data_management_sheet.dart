import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'settings_view_model.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/haptics.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/confirmation_dialog.dart';
import '../../core/widgets/sheet_title.dart';

/// Modal bottom sheet for local data backup, restore, and wipe operations.
class DataManagementSheet extends StatelessWidget {
  const DataManagementSheet({super.key});

  static Future<void> show(BuildContext context) {
    Haptics.lightHaptic();
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const DataManagementSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // Strings follow the shell's language; the actions belong to the
    // settings feature's ViewModel.
    final strings = AppLocalizations.of(context)!;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: SheetTitle(strings.dataTitle),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(
                Icons.file_download_outlined,
                color: colorScheme.primary,
              ),
              title: Text(strings.dataExport),
              subtitle: Text(strings.dataExportDesc),
              onTap: () => _handleExport(context),
            ),
            ListTile(
              leading: Icon(
                Icons.file_upload_outlined,
                color: colorScheme.primary,
              ),
              title: Text(strings.dataImport),
              subtitle: Text(strings.dataImportDesc),
              onTap: () => _handleImport(context),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Divider(),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: colorScheme.error,
              ),
              title: Text(
                strings.dataClearAll,
                style: TextStyle(
                  color: colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(strings.dataClearDesc),
              onTap: () => _handleClearData(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleImport(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return _runDataAction(
      context,
      action: (settings) => settings.importData(),
      successMessage: strings.msgImported,
      errorMessage: strings.msgImportError,
      errorLog: 'Error importing data',
    );
  }

  Future<void> _handleExport(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return _runDataAction(
      context,
      action: (settings) async {
        await settings.exportData();
        return true;
      },
      successMessage: strings.msgExported,
      errorMessage: strings.msgExportError,
      errorLog: 'Error exporting data',
    );
  }

  /// The reporting shape both data actions share: close the sheet,
  /// run the action, then report the outcome — success haptic and
  /// message, or the generic error message with the detail kept in
  /// the log. The action answers whether anything happened: a false
  /// (the user dismissed the import picker) reports nothing.
  Future<void> _runDataAction(
    BuildContext context, {
    required Future<bool> Function(SettingsViewModel settings) action,
    required String successMessage,
    required String errorMessage,
    required String errorLog,
  }) async {
    final settings = context.read<SettingsViewModel>();
    // The sheet closes immediately, so its context is unmounted before the
    // async work finishes; messenger must be captured first or the
    // confirmation snackbar would be silently dropped.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    try {
      final done = await action(settings);
      if (!done) return;
      Haptics.successHaptic();
      showAppSnackBar(messenger, successMessage);
    } catch (e) {
      // The raw exception is diagnostics, not UI copy: the user gets the
      // localized generic message, the detail stays in the log.
      if (kDebugMode) debugPrint('$errorLog: $e');
      Haptics.errorHaptic();
      showAppSnackBar(messenger, errorMessage, isError: true);
    }
  }

  void _handleClearData(BuildContext context) {
    final settings = context.read<SettingsViewModel>();
    final strings = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigatorContext = Navigator.of(context).context;
    Navigator.pop(context);
    showDialog<void>(
      context: navigatorContext,
      builder: (_) => ConfirmationDialog(
        title: strings.dataClearTitle,
        content: strings.dataClearMsg,
        confirmText: strings.dataClearConfirm,
        onConfirm: () async {
          try {
            await settings.clearAllData();
            Haptics.heavyHaptic();
            showAppSnackBar(messenger, strings.msgCleared);
          } catch (e) {
            if (kDebugMode) debugPrint('Error clearing data: $e');
            Haptics.errorHaptic();
            showAppSnackBar(messenger, strings.msgClearError, isError: true);
          }
        },
      ),
    );
  }
}
