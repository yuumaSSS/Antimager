import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:showcaseview/showcaseview.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../l10n/app_localizations.dart';
import 'tab_visits.dart';
import 'widgets/nav_wheel.dart';
import '../features/chatbot/presentation/screens/chat_screen.dart';
import '../features/daily_plan/presentation/screens/daily_plan_screen.dart';
import '../features/health/presentation/screens/health_screen.dart';
import '../features/onboarding/presentation/tour.dart';
import '../features/rewards/presentation/screens/reward_center_screen.dart';
import '../features/settings/presentation/providers/settings_providers.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/statistics/presentation/screens/statistics_screen.dart';
import '../features/tasks/presentation/screens/task_board_screen.dart';
import '../features/tracker/presentation/screens/tracker_screen.dart';

/// Root navigation shell with a **horizontal wheel** of tabs at the bottom
/// (PRD §7). The wheel scrolls so all six destinations fit comfortably no
/// matter how many screens there are — the centred item is the active tab.
///
/// Uses an [IndexedStack] so each tab keeps its scroll position and state when
/// switching. Hosts the [ShowCaseWidget] for the first-run guided tour, which
/// highlights real UI (summary, quadrants, add button, nav wheel) in place of a
/// separate tutorial screen.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ShowCaseWidget(
      blurValue: 1,
      // A "Skip" action on every step ends the whole tour. Marking onboarding
      // done happens when the tour starts (see _Shell), so skipping — which
      // only dismisses — won't make it reappear next launch.
      globalTooltipActions: [
        TooltipActionButton(
          type: TooltipDefaultActionType.skip,
          name: l.skip,
          backgroundColor: Colors.transparent,
          textStyle: TextStyle(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
      ],
      globalTooltipActionConfig: const TooltipActionConfig(
        alignment: MainAxisAlignment.end,
        position: TooltipActionPosition.inside,
      ),
      // As each step begins, ask the shell to show the tab that step lives on.
      onStart: (_, key) =>
          ref.read(tourTabProvider.notifier).state = TourKeys.tabFor(key),
      onFinish: () =>
          ref.read(settingsRepositoryProvider).setOnboardingCompleted(true),
      builder: (_) => const _Shell(),
    );
  }
}

class _Shell extends ConsumerStatefulWidget {
  const _Shell();

  @override
  ConsumerState<_Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<_Shell> {
  int _index = 0;

  /// Drives the horizontal nav wheel; the centred item is the active tab.
  final FixedExtentScrollController _wheel =
      FixedExtentScrollController(initialItem: 0);

  /// Indices that have been visited and therefore built. Tabs are built lazily
  /// on first visit (then kept alive by the [IndexedStack]) so cold start only
  /// builds the first tab instead of all six at once.
  final Set<int> _built = {0};

  // Order must match `AppTabs` and the tour's tab indices (`TourKeys.steps`).
  static const _tabs = <Widget>[
    TaskBoardScreen(),
    DailyPlanScreen(),
    RewardCenterScreen(),
    StatisticsScreen(),
    TrackerScreen(),
    HealthScreen(),
    ChatScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Auto-start the tour on first run, once the first frame has laid out the
    // showcase targets.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final completed =
          ref.read(settingsProvider).valueOrNull?.onboardingCompleted ?? true;
      if (!completed) {
        _startTour();
        // Mark done now (not only on finish) so that skipping the tour — which
        // merely dismisses it — doesn't bring it back on the next launch.
        ref.read(settingsRepositoryProvider).setOnboardingCompleted(true);
      }
    });
  }

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }

  /// Selects [index], lazily building its tab, and keeps the wheel centred on
  /// it. [animate] scrolls the wheel (for external/tour-driven changes); the
  /// wheel's own `onSelectedItemChanged` passes false to avoid a feedback loop.
  void _select(int index, {bool animate = true}) {
    if (index != _index) {
      setState(() {
        _index = index;
        _built.add(index);
      });
      // Lets screens replay their entrance animation on every visit.
      ref.read(tabVisitProvider(index).notifier).state++;
    }
    if (animate && _wheel.hasClients && _wheel.selectedItem != index) {
      _wheel.animateToItem(
        index,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _startTour() {
    if (!mounted) return;
    // The tour spans every tab, so build them all up front — that mounts each
    // step's showcase target (kept alive but offstage by the IndexedStack), and
    // onStart brings the relevant tab onstage as each step begins.
    setState(() {
      _built.addAll({for (var i = 0; i < _tabs.length; i++) i});
      _index = 0;
    });
    if (_wheel.hasClients) _wheel.jumpToItem(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ShowCaseWidget.of(context).startShowCase(TourKeys.all);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    // Replay requests from Settings → Replay tutorial.
    ref.listen(replayTourProvider, (prev, next) {
      if (next != (prev ?? 0)) _startTour();
    });

    // The tour drives the visible tab as it steps across screens.
    ref.listen(tourTabProvider, (_, tab) {
      if (tab != null && tab != _index && mounted) _select(tab);
    });

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _tabs.length; i++)
            _built.contains(i) ? _tabs[i] : const SizedBox.shrink(),
        ],
      ),
      // A slim, centred floating pill — only ~3 tabs are visible at once; the
      // rest scroll/curve in. NavWheelDock keeps it short (it must not expand
      // into the body) and centred.
      bottomNavigationBar: NavWheelDock(
        child: tourStep(
          context,
          key: TourKeys.nav,
          title: l.tourNavTitle,
          description: l.tourNavBody,
          tooltipPosition: TooltipPosition.top,
          targetPadding: const EdgeInsets.all(6),
          targetShape: const StadiumBorder(),
          child: _GlassNavBar(
            child: NavWheel(
              controller: _wheel,
              selectedIndex: _index,
              destinations: _destinations(l),
              onSelected: _select,
            ),
          ),
        ),
      ),
    );
  }

  static List<NavWheelDestination> _destinations(AppLocalizations l) => [
        NavWheelDestination(
            icon: Icons.grid_view_outlined,
            selectedIcon: Icons.grid_view_rounded,
            label: l.navTasks),
        NavWheelDestination(
            icon: Icons.event_note_outlined,
            selectedIcon: Icons.event_note_rounded,
            label: l.navPlan),
        NavWheelDestination(
            icon: Icons.card_giftcard_outlined,
            selectedIcon: Icons.card_giftcard_rounded,
            label: l.navRewards),
        NavWheelDestination(
            icon: Icons.insights_outlined,
            selectedIcon: Icons.insights_rounded,
            label: l.navStats),
        NavWheelDestination(
            icon: Icons.track_changes_outlined,
            selectedIcon: Icons.track_changes_rounded,
            label: l.navTracker),
        NavWheelDestination(
            icon: Icons.monitor_heart_outlined,
            selectedIcon: Icons.monitor_heart_rounded,
            label: l.navHealth),
        NavWheelDestination(
            icon: Icons.chat_bubble_outline_rounded,
            selectedIcon: Icons.chat_bubble_rounded,
            label: l.navCoach),
        NavWheelDestination(
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings_rounded,
            label: l.navSettings),
      ];
}

/// Tactile pill for the floating navigation wheel — crisp surface fill, clean
/// outline, subtle Duolingo bottom lip, and soft ambient shadow.
class _GlassNavBar extends StatelessWidget {
  const _GlassNavBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(NavWheel.height / 2);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface(dark),
        borderRadius: radius,
        border: Border.all(
          color: AppColors.outline(dark),
          width: AppSpacing.line,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.lip(dark),
            offset: const Offset(0, AppSpacing.cardDepth),
            blurRadius: 0,
          ),
          BoxShadow(
            color: AppColors.shadow(dark),
            blurRadius: 18,
            offset: const Offset(0, 8),
            spreadRadius: -6,
          ),
        ],
      ),
      // Inner clip keeps the wheel's curved-away items inside the pill.
      child: ClipRRect(borderRadius: radius, child: child),
    );
  }
}
