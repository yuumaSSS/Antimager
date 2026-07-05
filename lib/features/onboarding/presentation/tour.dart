import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../core/theme/app_spacing.dart';

// Let screens set a step's tooltip side via just the tour import.
export 'package:showcaseview/showcaseview.dart' show TooltipPosition;

/// Shared `GlobalKey`s for each step of the in-app guided tour (a
/// `showcaseview` walkthrough that highlights real UI instead of a separate
/// tutorial screen). Targets live across several tabs, so the keys are
/// referenced from `AppShell` and each tab screen, and [steps] records which
/// tab each target sits on so the tour can switch tabs as it advances.
class TourKeys {
  TourKeys._();

  static final summary = GlobalKey();
  static final quadrants = GlobalKey();
  static final addTask = GlobalKey();
  static final organize = GlobalKey();
  static final nav = GlobalKey();
  static final plan = GlobalKey();
  static final rewards = GlobalKey();
  static final assistant = GlobalKey();
  static final stats = GlobalKey();
  static final tracker = GlobalKey();
  static final trackerAdd = GlobalKey();
  static final health = GlobalKey();
  static final healthBmi = GlobalKey();

  /// The ordered tour: each step paired with the tab index it lives on.
  static List<(GlobalKey, int)> get steps => [
        (summary, 0),
        (quadrants, 0),
        (addTask, 0),
        (organize, 0),
        (nav, 0),
        // Tab 1 is Daily Plan; the rest shift right by one.
        (plan, 1),
        (rewards, 2),
        (assistant, 3),
        (stats, 4),
        // Tab 5 is the Tracker (before Settings, which has no step).
        (tracker, 5),
        (trackerAdd, 5),
        // Tab 6 is Health (BMI + AI meal plan); Settings still has no step.
        (health, 6),
        (healthBmi, 6),
      ];

  static List<GlobalKey> get all => [for (final s in steps) s.$1];

  /// The tab a given showcase target belongs to (defaults to 0).
  static int tabFor(GlobalKey? key) =>
      steps.firstWhere((s) => s.$1 == key, orElse: () => (key!, 0)).$2;
}

/// Bumping this asks [AppShell] to (re)start the tour — used by Settings →
/// Replay tutorial. A counter (not a bool) so repeated taps each fire.
final replayTourProvider = StateProvider<int>((ref) => 0);

/// The tab the tour wants visible for the current step. Set from the
/// `ShowCaseWidget.onStart` callback; the shell watches it to switch tabs.
final tourTabProvider = StateProvider<int?>((ref) => null);

/// Wraps [child] in a [Showcase] step styled to match the app's surfaces.
Showcase tourStep(
  BuildContext context, {
  required GlobalKey key,
  required String title,
  required String description,
  required Widget child,
  ShapeBorder? targetShape,
  EdgeInsets targetPadding = const EdgeInsets.all(AppSpacing.sm),
  TooltipPosition? tooltipPosition,
}) {
  final theme = Theme.of(context);
  final dark = theme.brightness == Brightness.dark;
  return Showcase(
    key: key,
    title: title,
    description: description,
    // Keep the tooltip clear of the target so it doesn't run into the system
    // navigation bar for bottom-anchored targets (the add-task FAB, nav bar).
    tooltipPosition: tooltipPosition,
    tooltipBackgroundColor: dark ? const Color(0xFF1F1E2B) : Colors.white,
    textColor: theme.colorScheme.onSurface,
    titleTextStyle: theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w800,
    ),
    descTextStyle: theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    ),
    tooltipBorderRadius: BorderRadius.circular(AppSpacing.radius),
    targetShapeBorder: targetShape ??
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
    targetPadding: targetPadding,
    child: child,
  );
}
