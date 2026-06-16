import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/celebration.dart';
import '../../../shared/widgets/glass.dart';
import 'achievement_ui.dart';
import 'providers/achievement_providers.dart';

/// Evaluates achievements and, for each one newly unlocked, fires a celebration
/// burst and shows a glass snackbar. Call after any action that can change
/// progress (e.g. completing a task).
///
/// Safe to call without awaiting; it guards on [context] being mounted.
Future<void> evaluateAchievements(BuildContext context, WidgetRef ref) async {
  final unlocked = await ref.read(evaluateAchievementsProvider)();
  if (unlocked.isEmpty || !context.mounted) return;

  final l = AppLocalizations.of(context);
  ref.read(celebrationProvider.notifier).celebrate();
  for (final def in unlocked) {
    if (!context.mounted) return;
    showGlassSnackBar(
      context,
      '${l.achievementUnlocked} ${def.name(l)}',
      kind: GlassSnackKind.success,
      duration: const Duration(seconds: 3),
    );
  }
}
