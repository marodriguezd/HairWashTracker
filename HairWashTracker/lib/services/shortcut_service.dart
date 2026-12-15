import 'package:quick_actions/quick_actions.dart';

/// Keeps the launcher's "Wash today" shortcut registered.
///
/// Injectable so the controller's shortcut handling can be tested without
/// the plugin's platform channel.
abstract class IShortcutService {
  /// Shortcut type reported back when the user picks the wash-today entry.
  static const String washTodayType = 'wash_today';

  /// Routes shortcut activations to [onAction].
  ///
  /// Registered up front, before any state exists: on a cold start from
  /// the shortcut the platform delivers the action as soon as the handler
  /// exists, which can be long before the caller has loaded its state, so
  /// the caller must tolerate (and queue) early activations.
  void initialize(void Function(String type) onAction);

  /// Re-asks the platform for the shortcut action that launched the app.
  ///
  /// The plugin reads the launch action while [initialize] runs, and that
  /// read races the platform side on a cold start: the activity may not be
  /// attached yet, in which case the read answers nothing and nobody asks
  /// again — the tap is lost (reproduced on hardware against 1.2.0, where
  /// the shortcut only worked with the app already running). Calling this
  /// once the app is up repeats the read at a moment when both sides are
  /// known to be ready. The platform consumes the action as it answers,
  /// so a launch that was already delivered is never reported twice.
  void recoverLaunchAction();

  /// Publishes the shortcut item with its localized [washTodayTitle].
  ///
  /// Separate from [initialize] because the title follows the in-app
  /// language, which is only known once the persisted preferences have
  /// loaded; the item is (re)published then, in the language in effect.
  void setWashTodayTitle(String washTodayTitle);
}

/// [IShortcutService] backed by the `quick_actions` plugin.
class ShortcutService implements IShortcutService {
  final QuickActions _quickActions = const QuickActions();
  void Function(String type)? _onAction;

  @override
  void initialize(void Function(String type) onAction) {
    _onAction = onAction;
    _quickActions.initialize(onAction);
  }

  @override
  void recoverLaunchAction() {
    final onAction = _onAction;
    if (onAction == null) return;
    // Initializing again is what makes the plugin repeat its launch-action
    // read; the handler registration itself is idempotent.
    _quickActions.initialize(onAction);
  }

  @override
  void setWashTodayTitle(String washTodayTitle) {
    _quickActions.setShortcutItems(<ShortcutItem>[
      ShortcutItem(
        type: IShortcutService.washTodayType,
        localizedTitle: washTodayTitle,
        // Resolved natively as a drawable first, then a mipmap: the app's
        // launcher icon lives in the mipmap folders under this name.
        icon: 'launcher_icon',
      ),
    ]);
  }
}
