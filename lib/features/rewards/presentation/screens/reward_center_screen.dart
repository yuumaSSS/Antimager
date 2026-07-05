import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/tab_visits.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/pop_in.dart';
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
    // Folding the visit count into the PopIn keys remounts them, so the
    // entrance replays every time this tab is opened.
    final visit = ref.watch(tabVisitProvider(AppTabs.rewards));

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
                child: PopIn(
                  key: ValueKey('rewards-balance-$visit'),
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
                      for (var i = 0; i < rewards.length; i++)
                        PopIn(
                          key: ValueKey('reward-$visit-${rewards[i].id}'),
                          // Staggered; capped so a long list never waits.
                          delay: Duration(milliseconds: 60 + 40 * (i < 8 ? i : 8)),
                          child: RewardTile(
                            reward: rewards[i],
                            totalPoints: points,
                            onRedeem: () => _redeem(context, ref, rewards[i]),
                            onEdit: () => _editReward(context, rewards[i]),
                            onDelete: () =>
                                _deleteReward(context, ref, rewards[i]),
                          ),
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

  void _editReward(BuildContext context, Reward reward) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RewardFormScreen(existing: reward)),
    );
  }

  Future<void> _deleteReward(
    BuildContext context,
    WidgetRef ref,
    Reward reward,
  ) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.deleteRewardTitle,
      message: l.deleteRewardMessage(reward.name),
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final result = await ref.read(rewardRepositoryProvider).deleteReward(
          reward.id,
        );
    if (!context.mounted) return;
    result.fold(
      (failure) => showGlassSnackBar(
        context,
        failure.message,
        kind: GlassSnackKind.error,
      ),
      (_) => showGlassSnackBar(
        context,
        l.rewardDeleted(reward.name),
        kind: GlassSnackKind.success,
      ),
    );
  }
}
