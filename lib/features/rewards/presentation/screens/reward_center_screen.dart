import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../onboarding/presentation/tour.dart';
import '../../domain/entities/reward.dart';
import '../providers/reward_providers.dart';
import '../widgets/reward_tile.dart';
import 'reward_form_screen.dart';
import 'redemption_history_screen.dart';

/// The Reward Center: total points, custom rewards and redemption (PRD §7).
class RewardCenterScreen extends ConsumerWidget {
  const RewardCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final rewardsAsync = ref.watch(rewardsProvider);
    final points = ref.watch(totalPointsProvider);

    return Scaffold(
      appBar: glassAppBar(
        title: Text(l.rewards),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: l.redemptionHistory,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const RedemptionHistoryScreen(),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_reward_center',
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const RewardFormScreen())),
        icon: const Icon(Icons.add),
        label: Text(l.newReward),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: tourStep(
                context,
                key: TourKeys.rewards,
                title: l.tourRewardsTitle,
                description: l.tourRewardsBody,
                tooltipPosition: TooltipPosition.bottom,
                child: GlassContainer(
                  tint: AppColors.accent,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: AppColors.accent,
                        size: 32,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.yourBalance,
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            l.pointsValue(points),
                            style: theme.textTheme.headlineSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: AsyncValueView<List<Reward>>(
                value: rewardsAsync,
                data: (rewards) {
                  if (rewards.isEmpty) {
                    return EmptyState(
                      icon: Icons.card_giftcard_rounded,
                      title: l.noRewardsTitle,
                      message: l.noRewardsMessage,
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    children: [
                      for (final reward in rewards)
                        RewardTile(
                          reward: reward,
                          totalPoints: points,
                          onRedeem: () => _redeem(context, ref, reward),
                          onLongPress: () => _rewardMenu(context, ref, reward),
                        ),
                      const SizedBox(height: 80),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _redeem(
    BuildContext context,
    WidgetRef ref,
    Reward reward,
  ) async {
    final result = await ref.read(redeemRewardProvider)(reward.id);
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    result.fold(
      (failure) => showGlassSnackBar(
        context,
        failure.message,
        kind: GlassSnackKind.error,
      ),
      (_) => showGlassSnackBar(
        context,
        l.rewardRedeemed(reward.name),
        kind: GlassSnackKind.success,
      ),
    );
  }

  Future<void> _rewardMenu(
    BuildContext context,
    WidgetRef ref,
    Reward reward,
  ) async {
    final l = AppLocalizations.of(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: Text(l.edit),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: Text(l.delete),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;

    if (action == 'edit') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => RewardFormScreen(existing: reward)),
      );
    } else if (action == 'delete') {
      final confirmed = await showConfirmDialog(
        context,
        title: l.deleteRewardTitle,
        message: l.deleteRewardMessage(reward.name),
        confirmLabel: l.delete,
        destructive: true,
      );
      if (confirmed) {
        await ref.read(rewardRepositoryProvider).deleteReward(reward.id);
      }
    }
  }
}
