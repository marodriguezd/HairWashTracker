import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:hair_wash_tracker/features/home/home_view_model.dart';
import 'package:hair_wash_tracker/l10n/app_localizations.dart';

import 'calendar_widget.dart';
import '../settings/data_management_sheet.dart';
import '../../core/widgets/frosted_navigation_bar.dart';
import '../stats/monthly_washes_widget.dart';
import '../../core/theme/app_theme.dart';
import '../../utils/haptics.dart';
import '../settings/settings_page.dart';
import '../stats/stats_page.dart';

typedef _NavTab = ({IconData icon, IconData selectedIcon, String label});

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // The widget's background callback may have logged a wash while
      // the app was away; reload before the next in-app save can
      // overwrite it (audit finding A3).
      context.read<HomeViewModel>().refreshEventsFromStorage();
    }
  }

  String _titleForIndex(AppLocalizations strings, int index) => switch (index) {
    0 => strings.appTitle,
    1 => strings.pageStatistics,
    _ => strings.navSettings,
  };

  /// Single source for the bottom bar and the rail, so a new destination cannot
  /// drift between the two layouts.
  List<_NavTab> _tabs(AppLocalizations strings) => [
    (
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
      label: strings.navCalendar,
    ),
    (
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
      label: strings.navStats,
    ),
    (
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: strings.navSettings,
    ),
  ];

  void _select(int index) {
    Haptics.selectionHaptic();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    // The generated localizations are an inherited dependency: a
    // language change at the root reloads them and rebuilds this page
    // with the new strings, no view-model watch needed.
    final strings = AppLocalizations.of(context)!;
    final tabs = _tabs(strings);
    final appBar = AppBar(
      title: Text(_titleForIndex(strings, _index)),
      actions: [
        IconButton(
          tooltip: strings.tooltipDataMgmt,
          icon: const Icon(Icons.folder_outlined),
          onPressed: () => DataManagementSheet.show(context),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMedium = constraints.maxWidth >= 600;
        final body = _AdaptiveBody(index: _index, onSelect: _select);

        if (isMedium) {
          return Scaffold(
            appBar: appBar,
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final tab in tabs)
                      NavigationRailDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: Text(tab.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: appBar,
          // The body runs under the floating bar so its backdrop blur
          // has live content to frost; each page leaves enough room at
          // the end of its scroll for the last item to clear the island.
          extendBody: true,
          body: body,
          bottomNavigationBar: FrostedNavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            destinations: [
              for (final tab in tabs)
                NavigationDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.selectedIcon),
                  label: tab.label,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _AdaptiveBody extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  const _AdaptiveBody({required this.index, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    if (index == 1) {
      return StatsPage(embed: true, onAddWash: () => onSelect(0));
    }
    if (index == 2) return const SettingsPage(embed: true);
    final scheme = Theme.of(context).colorScheme;
    // The gradient backdrop belongs to this tab alone, deliberately
    // (visual-finesse decision D5, 23 Dec 2026): the calendar is the
    // landing screen and carries the app's one decorative backdrop,
    // while the stats and settings tabs sit on the flat surface —
    // data and settings surfaces stay plain by house norm.
    final gradientColors = [
      scheme.surface,
      scheme.surfaceContainerHighest.withValues(alpha: 0.5),
    ];
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppTheme.contentMaxWidth,
            ),
            child: const SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 16),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    // Swiping is owned by the calendar's own page view; an
                    // outer drag detector steals the gesture and silently
                    // drops slow drags.
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CalendarWidget(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: MonthlyWashesWidget(),
                  ),
                  // Room for the monthly card to scroll clear of the
                  // floating navigation island above the bottom edge.
                  SizedBox(height: frostedNavigationBarClearance + 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
