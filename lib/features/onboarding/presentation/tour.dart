import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../core/theme/app_spacing.dart';

/// Shared `GlobalKey`s for each step of the in-app guided tour (a
/// `showcaseview` walkthrough that highlights real UI instead of a separate
/// tutorial screen). The targets live on the Tasks tab and the nav bar, so the
/// keys are referenced from both `TaskBoardScreen` and `AppShell`.
class TourKeys {
  TourKeys._();

  static final summary = GlobalKey();
  static final quadrants = GlobalKey();
  static final addTask = GlobalKey();
  static final nav = GlobalKey();

  /// The tour order.
  static List<GlobalKey> get all => [summary, quadrants, addTask, nav];
}

/// Bumping this asks [AppShell] to (re)start the tour — used by Settings →
/// Replay tutorial. A counter (not a bool) so repeated taps each fire.
final replayTourProvider = StateProvider<int>((ref) => 0);

/// Wraps [child] in a [Showcase] step styled to match the app's surfaces.
Showcase tourStep(
  BuildContext context, {
  required GlobalKey key,
  required String title,
  required String description,
  required Widget child,
  ShapeBorder? targetShape,
  EdgeInsets targetPadding = const EdgeInsets.all(AppSpacing.sm),
}) {
  final theme = Theme.of(context);
  final dark = theme.brightness == Brightness.dark;
  return Showcase(
    key: key,
    title: title,
    description: description,
    tooltipBackgroundColor:
        dark ? const Color(0xFF1F1E2B) : Colors.white,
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
