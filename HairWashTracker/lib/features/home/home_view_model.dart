import 'package:material_ui/material_ui.dart';

import '../../app/app_view_model.dart';
import '../../l10n/app_localizations.dart';
import '../../domain/models/wash_event.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../data/repositories/wash_repository.dart';
import '../../data/services/reminder_service.dart';
import '../../data/services/shortcut_service.dart';
import '../../data/services/widget_sync_service.dart';
import '../../data/wash_history.dart';
import '../../utils/haptics.dart';

/// ViewModel for the home feature: the orchestration around the shared
/// [WashHistory] — loading it at startup, persisting its mutations and
/// keeping the three platform surfaces that follow the history (the
/// scheduled reminder, the home-screen widget and the launcher
/// shortcut) in step with it.
///
/// The event list itself lives in the history store and the shell state
/// in [AppViewModel]; this ViewModel owns neither — it coordinates
/// them. It is the last surface to leave the old single-controller
/// shape: the shell (P3), settings (P3) and stats (P4) features already
/// took theirs, so the home orchestration is what remained (MVVM
/// migration, plan piece P5).
class HomeViewModel extends ChangeNotifier {
  final WashRepository _repository;
  final PreferencesRepository _preferences;
  final AppViewModel _appViewModel;
  final WashHistory _history;

  /// Whether this ViewModel created its [AppViewModel] (no instance was
  /// injected) and therefore disposes it; an injected one belongs to
  /// the provider tree that created it.
  final bool _ownsAppViewModel;

  /// The same ownership rule as [_ownsAppViewModel], for the history
  /// store.
  final bool _ownsHistory;
  final IReminderService? _reminders;
  final IWidgetSyncService? _widgetSync;
  final IShortcutService? _shortcuts;

  /// The effective language the reminder, widget and shortcut texts were
  /// last published in. Compared against the shell's current language on
  /// every shell change so only an actual language change republishes
  /// them (audit finding A5).
  String? _lastSyncedLanguage;
  bool _initialized = false;

  /// Set when [_initialize] has run to completion, tail included. The
  /// shell-change reaction republishes only after this: the AppViewModel
  /// notifies its load synchronously before its `ready` future resumes
  /// the startup tail, so without the gate that notification would
  /// republish once on its own and the tail would publish the same
  /// surfaces a second time.
  bool _startupComplete = false;
  bool _pendingWashTodayShortcut = false;

  /// Set once any wash-today activation has reached the handler this
  /// session. The end-of-load launch-action recovery consults it so the
  /// launch that launched the app can never toggle today twice.
  bool _shortcutActionHandled = false;

  /// Set when the initial load has failed for good: [_initialized] then
  /// stays false all session, and shortcut taps must be dropped rather
  /// than queued into a queue that can never drain (audit finding A9).
  bool _initialLoadFailed = false;

  bool _disposed = false;

  HomeViewModel({
    required this._repository,
    PreferencesRepository? preferencesRepository,
    AppViewModel? appViewModel,
    WashHistory? history,
    IReminderService? reminderService,
    IWidgetSyncService? widgetSyncService,
    IShortcutService? shortcutService,
  }) : _preferences = preferencesRepository ?? PreferencesRepository(),
       _appViewModel =
           appViewModel ??
           AppViewModel(preferencesRepository: preferencesRepository),
       _ownsAppViewModel = appViewModel == null,
       _history = history ?? WashHistory(),
       _ownsHistory = history == null,
       _reminders = reminderService,
       _widgetSync = widgetSyncService,
       _shortcuts = shortcutService {
    _appViewModel.addListener(_onAppStateChanged);
    _registerShortcutHandler();
    _initialize();
  }

  /// The app shell's ViewModel: theme and language state, owned by the
  /// provider tree when injected, by this ViewModel otherwise.
  AppViewModel get appViewModel => _appViewModel;

  /// The shared in-memory history store: the event list, the focused
  /// month and the derived caches, owned by the provider tree when
  /// injected, by this ViewModel otherwise.
  WashHistory get history => _history;

  /// The generated localizations for the shell's effective language.
  ///
  /// The texts this ViewModel composes — the reminder, the widget
  /// republication, the shortcut title — are produced outside the
  /// widget tree, where `AppLocalizations.of` cannot reach,
  /// so they resolve through the per-locale lookup in the same
  /// effective language the pages render in.
  AppLocalizations get _strings =>
      lookupAppLocalizations(Locale(_appViewModel.effectiveLanguageCode));

  /// Runs a best-effort side effect — a preference write, a platform
  /// sync — logging a failure instead of propagating it: the in-memory
  /// state has already moved on, and a storage or platform error must
  /// not break the interaction that triggered the effect. [errorLabel]
  /// is the log line's prefix, kept specific per call site (audit
  /// finding C4).
  Future<void> _guarded(
    Future<void> Function() action,
    String errorLabel,
  ) async {
    try {
      await action();
    } catch (e) {
      debugPrint('$errorLabel: $e');
    }
  }

  /// Reacts to app-shell changes (theme, language) from the [AppViewModel].
  ///
  /// A change of the effective language republishes the three surfaces
  /// whose text is composed in the language in effect when they are
  /// published — the scheduled reminder, the home widget and the
  /// launcher shortcut: none of them follows an in-app language change
  /// on its own, so without this republish they would keep the old
  /// language until the next launch (audit finding A5). Same trio, same
  /// order as the startup load. Before the initial load lands, the
  /// load's own tail performs the republish, so the reaction waits for
  /// the startup gate. Rebuilding pages is not this reaction's job: the
  /// pages watch the shell and the history store directly.
  void _onAppStateChanged() {
    if (_disposed) return;
    if (!_startupComplete) return;
    final language = _appViewModel.effectiveLanguageCode;
    if (language == _lastSyncedLanguage) return;
    _lastSyncedLanguage = language;
    _syncReminder();
    _syncWidget();
    _publishShortcutTitle();
  }

  /// Replaces the note and products of an existing wash day.
  ///
  /// Details never create a wash: creation stays with [toggleWashDay], so a
  /// stray editor save cannot log a day the user never marked. Future days
  /// are ignored for the same reason toggling them is.
  void setWashDetails(
    DateTime day, {
    String? note,
    List<String> products = const [],
  }) {
    if (dayKeyOf(day) > dayKeyOf(DateTime.now())) return;
    final existing = _history.getEventsForDay(day);
    if (existing.isEmpty) return;
    _history.replaceEvent(
      WashEvent.create(
        date: existing.first.date,
        note: note,
        products: products,
      ),
    );
    // The store has published the change; only persistence remains.
    _saveEvents();
  }

  void toggleWashDay(DateTime day) {
    // A wash cannot be logged before it happens. The calendar can navigate
    // years into the future, and a future entry would anchor the prediction
    // and the counters to a day that has not occurred yet.
    if (dayKeyOf(day) > dayKeyOf(DateTime.now())) return;
    _history.toggleDay(day);
    _saveEvents();
    _syncReminder();
    _syncWidget();
  }

  /// Loads the wash history and publishes it in a single notification.
  ///
  /// The shell preferences load concurrently inside the [AppViewModel];
  /// the republish tail below awaits its readiness so the reminder, the
  /// widget and the shortcut are composed in the loaded language — the
  /// ordering the old single combined load provided.
  Future<void> _initialize() async {
    try {
      final events = await _repository.loadWashEvents();
      if (_disposed) return;
      _history.replaceEvents(events);
      _history.notifyListeners();
      _initialized = true;
      await _appViewModel.ready;
      if (_disposed) return;
      _lastSyncedLanguage = _appViewModel.effectiveLanguageCode;
      // The scheduled reminder (if any) was computed before this launch, so
      // re-derive it from the state just loaded: prediction, time and
      // language may all have moved since it was programmed. This runs
      // after the state is published so a slow or failing notification
      // plugin can never hold up the first frame.
      await _syncReminder();
      // Same reasoning for the home-screen widget: its texts were composed
      // before this launch (or by the background callback), so republish
      // them from the state just loaded.
      await _syncWidget();
      // The shortcut item is published only now: its title follows the
      // in-app language, which was not known before this load.
      _publishShortcutTitle();
      // A cold start from the shortcut delivers its action while this load
      // is still running; it was queued rather than applied to the empty
      // pre-load state, and lands now that the real state is in place.
      if (_pendingWashTodayShortcut) {
        _pendingWashTodayShortcut = false;
        _applyWashTodayShortcut();
      }
      // The startup delivery can still have missed the launch action
      // entirely (see IShortcutService.recoverLaunchAction); ask for it
      // now that the real state is in place and can take the toggle.
      _recoverLaunchAction();
      _startupComplete = true;
    } catch (e) {
      debugPrint('Error loading persisted state: $e');
      _initialLoadFailed = true;
      _startupComplete = true;
      if (_pendingWashTodayShortcut) {
        _pendingWashTodayShortcut = false;
        debugPrint(
          'Dropping the queued wash-today shortcut: the initial load failed',
        );
      }
    }
  }

  /// Re-reads the stored events and republishes them, re-deriving the
  /// reminder and the widget from the fresh list.
  ///
  /// The home widget's background callback writes through its own
  /// repository instance while the app is backgrounded; without this
  /// reload the in-memory list stays stale and the next in-app save
  /// silently overwrites the widget's toggle (audit finding A3). The
  /// home page calls this when the app returns to the foreground.
  Future<void> refreshEventsFromStorage() async {
    if (!_initialized || _disposed) return;
    try {
      final stored = await _repository.loadWashEvents();
      if (_disposed) return;
      _history.replaceEvents(stored);
      _history.notifyListeners();
      await _syncReminder();
      await _syncWidget();
    } catch (e) {
      debugPrint('Error refreshing events: $e');
    }
  }

  /// Re-derives the single scheduled reminder from the current state.
  ///
  /// Called after every change that feeds it — events, the reminder
  /// preference — so the notification can never point at a stale prediction.
  /// The notification text is localized here, at programming time, in the
  /// language currently in effect.
  ///
  /// The reminder settings are read back from the persisted preferences
  /// on every sync instead of being cached here: they are owned by the
  /// settings feature (SettingsViewModel) since the MVVM migration
  /// (plan piece P3), and a cached copy would go stale the moment the
  /// user changed them there. SettingsViewModel invokes this through
  /// [resyncReminder] right after persisting a change.
  Future<void> _syncReminder() async {
    final service = _reminders;
    if (service == null) return;
    final enabled = await _preferences.getReminderEnabled();
    final timeMinutes = await _preferences.getReminderTimeMinutes();
    if (_disposed) return;
    await _guarded(
      () => service.syncReminder(
        enabled: enabled,
        timeMinutes: timeMinutes,
        nextWashDate: _history.nextRecommendedWashDate,
        title: _strings.appTitle,
        body: _strings.notifWashDayBody,
        channelName: _strings.setReminders,
      ),
      'Error syncing wash reminder',
    );
  }

  /// Re-derives the scheduled reminder after a reminder preference
  /// changed outside this ViewModel; see [_syncReminder] for why the
  /// sync reads the persisted settings itself.
  Future<void> resyncReminder() => _syncReminder();

  /// Republishes the home-screen widget data from the current state.
  ///
  /// Called at the same points as [_syncReminder] — startup load, wash
  /// toggle, import, clear-all — so the widget can never show a prediction
  /// derived from events that no longer exist. Editing a wash's details
  /// skips it on purpose: details do not feed any widget text.
  Future<void> _syncWidget() async {
    final service = _widgetSync;
    if (service == null) return;
    await _guarded(
      () => service.syncWidget(events: _history.events, strings: _strings),
      'Error syncing home widget',
    );
  }

  /// Synchronous twin of [_guarded] for the shortcut service's
  /// fire-and-forget calls, which return no future to guard: a
  /// platform failure is logged and dropped, because the shortcut
  /// surface must never break the interaction that triggered the call.
  void _guardedSync(void Function() action, String errorLabel) {
    try {
      action();
    } catch (e) {
      debugPrint('$errorLabel: $e');
    }
  }

  /// Routes launcher shortcut activations into [_onShortcutAction].
  ///
  /// Registered from the constructor, before the initial load: on a cold
  /// start from the shortcut the platform delivers the action as soon as
  /// the handler exists, and dropping it because the state has not loaded
  /// yet would lose the user's tap entirely.
  void _registerShortcutHandler() {
    final service = _shortcuts;
    if (service == null) return;
    _guardedSync(
      () => service.initialize(_onShortcutAction),
      'Error registering launcher shortcut',
    );
  }

  void _publishShortcutTitle() {
    final service = _shortcuts;
    if (service == null) return;
    _guardedSync(
      () => service.setWashTodayTitle(_strings.widgetWashToday),
      'Error publishing launcher shortcut',
    );
  }

  /// Asks the platform to repeat its launch-action read, once, at the end
  /// of a successful initial load. Skipped when an activation already
  /// reached the handler this session: that launch was delivered, and
  /// asking again must not toggle today a second time.
  void _recoverLaunchAction() {
    final service = _shortcuts;
    if (service == null || _shortcutActionHandled) return;
    _guardedSync(
      service.recoverLaunchAction,
      'Error recovering the launch shortcut action',
    );
  }

  void _onShortcutAction(String type) {
    if (_disposed) return;
    if (type != IShortcutService.washTodayType) return;
    _shortcutActionHandled = true;
    if (_pendingWashTodayShortcut) {
      // The platform can deliver the same cold-start launch twice (see
      // IShortcutService.initialize); the tap is already queued and lands
      // once when the load completes, so the repeat must not apply on its
      // own — two toggles would cancel each other and the wash would be
      // lost, which is exactly what 1.2.0 and 1.2.1 did on hardware.
      return;
    }
    if (!_initialized) {
      if (_initialLoadFailed) {
        debugPrint('Dropping a wash-today shortcut: the initial load failed');
        return;
      }
      _pendingWashTodayShortcut = true;
      return;
    }
    _applyWashTodayShortcut();
  }

  /// The shortcut performs the calendar's own toggle, with the calendar's
  /// own feedback: the selection haptic that accompanies a day tap.
  void _applyWashTodayShortcut() {
    Haptics.selectionHaptic();
    toggleWashDay(DateTime.now());
  }

  Future<void> _saveEvents() async {
    await _guarded(
      () => _repository.saveWashEvents(_history.events),
      'Error saving events',
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _appViewModel.removeListener(_onAppStateChanged);
    // Only a ViewModel this one created itself is disposed here;
    // an injected one is owned by the provider tree.
    if (_ownsAppViewModel) _appViewModel.dispose();
    if (_ownsHistory) _history.dispose();
    super.dispose();
  }
}
