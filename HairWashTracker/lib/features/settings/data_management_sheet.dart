import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'settings_view_model.dart';
import '../../l10n/app_localizations_generated.dart';
import '../../core/theme/app_theme.dart';
import '../../utils/haptics.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/confirmation_dialog.dart';

/// Modal bottom sheet for local data backup, restore, and wipe operations.
class DataManagementSheet extends StatelessWidget {
  const DataManagementSheet({super.key});

  static Future<void> show(BuildContext context) {
    Haptics.lightHaptic();
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusDialog),
        ),
      ),
      builder: (_) => const DataManagementSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // Strings follow the shell's language; the actions belong to the
    // settings feature's ViewModel.
    final strings = AppLocalizationsGenerated.of(context)!;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                strings.dataTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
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

  Future<void> _handleImport(BuildContext context) async {
    final settings = context.read<SettingsViewModel>();
    final strings = AppLocalizationsGenerated.of(context)!;
    // The sheet closes immediately, so its context is unmounted before the
    // async work finishes; messenger must be captured first or the
    // confirmation snackbar would be silently dropped.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    try {
      final imported = await settings.importData();
      // Dismissing the picker is not an import: report nothing.
      if (!imported) return;
      Haptics.successHaptic();
      showAppSnackBar(messenger, strings.msgImported);
    } catch (e) {
      // The raw exception is diagnostics, not UI copy: the user gets the
      // localized generic message, the detail stays in the log.
      debugPrint('Error importing data: $e');
      Haptics.errorHaptic();
      showAppSnackBar(messenger, strings.msgImportError, isError: true);
    }
  }

  Future<void> _handleExport(BuildContext context) async {
    final settings = context.read<SettingsViewModel>();
    final strings = AppLocalizationsGenerated.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    try {
      await settings.exportData();
      Haptics.successHaptic();
      showAppSnackBar(messenger, strings.msgExported);
    } catch (e) {
      debugPrint('Error exporting data: $e');
      Haptics.errorHaptic();
      showAppSnackBar(messenger, strings.msgExportError, isError: true);
    }
  }

  void _handleClearData(BuildContext context) {
    final settings = context.read<SettingsViewModel>();
    final strings = AppLocalizationsGenerated.of(context)!;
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
            debugPrint('Error clearing data: $e');
            Haptics.errorHaptic();
            showAppSnackBar(messenger, strings.msgClearError, isError: true);
          }
        },
      ),
    );
  }
}
