import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:showcaseview/showcaseview.dart';

import '../l10n/app_localizations.dart';
import '../features/chatbot/presentation/screens/chat_screen.dart';
import '../features/daily_plan/presentation/screens/daily_plan_screen.dart';
import '../features/onboarding/presentation/tour.dart';
import '../features/rewards/presentation/screens/reward_center_screen.dart';
import '../features/settings/presentation/providers/settings_providers.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/statistics/presentation/screens/statistics_screen.dart';
import '../features/tasks/presentation/screens/task_board_screen.dart';

/// Root navigation shell with a 5-tab bottom navigation bar (PRD §7).
///
/// Uses an [IndexedStack] so each tab keeps its scroll position and state when
/// switching. Hosts the [ShowCaseWidget] for the first-run guided tour, which
/// highlights real UI (summary, quadrants, add button, nav bar) in place of a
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

  /// Indices that have been visited and therefore built. Tabs are built lazily
  /// on first visit (then kept alive by the [IndexedStack]) so cold start only
  /// builds the first tab instead of all five at once.
  final Set<int> _built = {0};

  static const _tabs = <Widget>[
    TaskBoardScreen(),
    DailyPlanScreen(),
    RewardCenterScreen(),
    ChatScreen(),
    StatisticsScreen(),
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

  void _startTour() {
    if (!mounted) return;
    // The tour spans every tab, so build them all up front — that mounts each
    // step's showcase target (kept alive but offstage by the IndexedStack), and
    // onStart brings the relevant tab onstage as each step begins.
    setState(() {
      _built.addAll({for (var i = 0; i < _tabs.length; i++) i});
      _index = 0;
    });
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
      if (tab != null && tab != _index && mounted) {
        setState(() => _index = tab);
      }
    });

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _tabs.length; i++)
            _built.contains(i) ? _tabs[i] : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: tourStep(
        context,
        key: TourKeys.nav,
        title: l.tourNavTitle,
        description: l.tourNavBody,
        // Sits at the very bottom — keep the tooltip above the system nav bar.
        tooltipPosition: TooltipPosition.top,
        targetPadding: EdgeInsets.zero,
        targetShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: _GlassNavBar(
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() {
              _index = i;
              _built.add(i);
            }),
            destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            label: l.navTasks,
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_note_outlined),
            selectedIcon: const Icon(Icons.event_note_rounded),
            label: l.navPlan,
          ),
          NavigationDestination(
            icon: const Icon(Icons.card_giftcard_outlined),
            selectedIcon: const Icon(Icons.card_giftcard_rounded),
            label: l.navRewards,
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: const Icon(Icons.chat_bubble_rounded),
            label: l.navCoach,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights_rounded),
            label: l.navStats,
          ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l.navSettings,
            ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Frosted-glass surface for the bottom navigation bar (rounded top, blurred
/// content behind it).
class _GlassNavBar extends StatelessWidget {
  const _GlassNavBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    const radius = BorderRadius.vertical(top: Radius.circular(26));

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: dark ? 0.12 : 0.6),
                Colors.white.withValues(alpha: dark ? 0.04 : 0.32),
              ],
            ),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: dark ? 0.16 : 0.7),
                width: 1,
              ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
