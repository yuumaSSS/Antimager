import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/widgets/pop_in.dart';
import '../../domain/achievement_catalog.dart';
import '../../domain/entities/achievement.dart';
import '../achievement_ui.dart';
import '../providers/achievement_providers.dart';

/// A grid of every achievement, showing which are unlocked (PRD §5).
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final unlocked = ref.watch(unlockedAchievementIdsProvider);
    final all = AchievementCatalog.all;

    return Scaffold(
      appBar: glassAppBar(title: Text(l.achievementsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              l.achievementsProgress(unlocked.length, all.length),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.95,
              children: [
                for (var i = 0; i < all.length; i++)
                  // A pushed route mounts fresh each time, so the one-shot
                  // entrance replays on every open without a visit key.
                  PopIn(
                    delay: Duration(milliseconds: 40 * (i < 8 ? i : 8)),
                    child: _AchievementCard(
                      def: all[i],
                      unlocked: unlocked.contains(all[i].id),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.def, required this.unlocked});

  final AchievementDef def;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final color = unlocked ? AppColors.accent : theme.colorScheme.onSurfaceVariant;

    return Opacity(
      opacity: unlocked ? 1 : 0.55,
      child: DepthCard(
        borderColor: unlocked ? AppColors.accent : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Icon(def.icon, size: 40, color: color),
                if (!unlocked)
                  Icon(Icons.lock_rounded,
                      size: 16, color: theme.colorScheme.onSurfaceVariant),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              def.name(l),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              unlocked ? def.description(l) : l.achievementLocked,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
