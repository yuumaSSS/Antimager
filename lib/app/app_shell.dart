import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../features/chatbot/presentation/screens/chat_screen.dart';
import '../features/rewards/presentation/screens/reward_center_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/statistics/presentation/screens/statistics_screen.dart';
import '../features/tasks/presentation/screens/task_board_screen.dart';

/// Root navigation shell with a 5-tab bottom navigation bar (PRD §7).
///
/// Uses an [IndexedStack] so each tab keeps its scroll position and state when
/// switching.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  /// Indices that have been visited and therefore built. Tabs are built lazily
  /// on first visit (then kept alive by the [IndexedStack]) so cold start only
  /// builds the first tab instead of all five at once.
  final Set<int> _built = {0};

  static const _tabs = <Widget>[
    TaskBoardScreen(),
    RewardCenterScreen(),
    ChatScreen(),
    StatisticsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _tabs.length; i++)
            _built.contains(i) ? _tabs[i] : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: _GlassNavBar(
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
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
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
