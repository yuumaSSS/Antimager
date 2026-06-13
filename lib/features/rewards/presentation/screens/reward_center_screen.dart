import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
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
    final rewardsAsync = ref.watch(rewardsProvider);
    final points = ref.watch(totalPointsProvider);

    return Scaffold(
      appBar: glassAppBar(
        title: const Text('Rewards'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Redemption history',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const RedemptionHistoryScreen(),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RewardFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Reward'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: GlassContainer(
                tint: AppColors.accent,
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded,
                        color: AppColors.accent, size: 32),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your balance',
                            style: theme.textTheme.bodyMedium),
                        Text('$points points',
                            style: theme.textTheme.headlineSmall),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: AsyncValueView<List<Reward>>(
                value: rewardsAsync,
                data: (rewards) {
                  if (rewards.isEmpty) {
                    return const EmptyState(
                      icon: Icons.card_giftcard_rounded,
                      title: 'No rewards yet',
                      message:
                          'Create rewards to treat yourself when you earn enough points.',
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg),
                    children: [
                      for (final reward in rewards)
                        RewardTile(
                          reward: reward,
                          totalPoints: points,
                          onRedeem: () => _redeem(context, ref, reward),
                          onLongPress: () =>
                              _rewardMenu(context, ref, reward),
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
      BuildContext context, WidgetRef ref, Reward reward) async {
    final result = await ref.read(redeemRewardProvider)(reward.id);
    if (!context.mounted) return;
    result.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
      (_) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text('Enjoy! "${reward.name}" redeemed.'),
        ),
      ),
    );
  }

  Future<void> _rewardMenu(
      BuildContext context, WidgetRef ref, Reward reward) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: const Text('Edit'),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Delete'),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;

    if (action == 'edit') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RewardFormScreen(existing: reward),
        ),
      );
    } else if (action == 'delete') {
      final confirmed = await showConfirmDialog(
        context,
        title: 'Delete reward?',
        message: 'This removes "${reward.name}".',
        confirmLabel: 'Delete',
        destructive: true,
      );
      if (confirmed) {
        await ref.read(rewardRepositoryProvider).deleteReward(reward.id);
      }
    }
  }
}
