import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/app_view_model.dart';
import '../../features/settings/settings_view_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/haptics.dart';
import 'app_snack_bar.dart';
import 'confirmation_dialog.dart';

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
    final strings = Provider.of<AppViewModel>(context);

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
                strings.tr('dataTitle'),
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
              title: Text(strings.tr('dataExport')),
              subtitle: Text(strings.tr('dataExportDesc')),
              onTap: () => _handleExport(context),
            ),
            ListTile(
              leading: Icon(
                Icons.file_upload_outlined,
                color: colorScheme.primary,
              ),
              title: Text(strings.tr('dataImport')),
              subtitle: Text(strings.tr('dataImportDesc')),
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
                strings.tr('dataClearAll'),
                style: TextStyle(
                  color: colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(strings.tr('dataClearDesc')),
              onTap: () => _handleClearData(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleImport(BuildContext context) async {
    final settings = context.read<SettingsViewModel>();
    final strings = context.read<AppViewModel>();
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
      showAppSnackBar(messenger, strings.tr('msgImported'));
    } catch (e) {
      // The raw exception is diagnostics, not UI copy: the user gets the
      // localized generic message, the detail stays in the log.
      debugPrint('Error importing data: $e');
      Haptics.errorHaptic();
      showAppSnackBar(messenger, strings.tr('msgImportError'), isError: true);
    }
  }

  Future<void> _handleExport(BuildContext context) async {
    final settings = context.read<SettingsViewModel>();
    final strings = context.read<AppViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    try {
      await settings.exportData();
      Haptics.successHaptic();
      showAppSnackBar(messenger, strings.tr('msgExported'));
    } catch (e) {
      debugPrint('Error exporting data: $e');
      Haptics.errorHaptic();
      showAppSnackBar(messenger, strings.tr('msgExportError'), isError: true);
    }
  }

  void _handleClearData(BuildContext context) {
    final settings = context.read<SettingsViewModel>();
    final strings = context.read<AppViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigatorContext = Navigator.of(context).context;
    Navigator.pop(context);
    showDialog<void>(
      context: navigatorContext,
      builder: (_) => ConfirmationDialog(
        title: strings.tr('dataClearTitle'),
        content: strings.tr('dataClearMsg'),
        confirmText: strings.tr('dataClearConfirm'),
        onConfirm: () async {
          try {
            await settings.clearAllData();
            Haptics.heavyHaptic();
            showAppSnackBar(messenger, strings.tr('msgCleared'));
          } catch (e) {
            debugPrint('Error clearing data: $e');
            Haptics.errorHaptic();
            showAppSnackBar(
              messenger,
              strings.tr('msgClearError'),
              isError: true,
            );
          }
        },
      ),
    );
  }
}
