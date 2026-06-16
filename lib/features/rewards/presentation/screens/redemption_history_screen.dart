import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../domain/entities/reward_redemption.dart';
import '../providers/reward_providers.dart';

/// Redemption history, capped at 50 most-recent entries (PRD §6.3, §6.9).
class RedemptionHistoryScreen extends ConsumerWidget {
  const RedemptionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(redemptionHistoryProvider);
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: glassAppBar(title: Text(l.redemptionHistory)),
      body: SafeArea(
        child: AsyncValueView<List<RewardRedemption>>(
          value: historyAsync,
          data: (history) {
            if (history.isEmpty) {
              return EmptyState(
                icon: Icons.history_rounded,
                title: l.noRedemptionsTitle,
                message: l.noRedemptionsMessage,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: history.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final entry = history[i];
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.success,
                    child: Icon(Icons.redeem_rounded, color: Colors.white),
                  ),
                  title: Text(entry.rewardName),
                  subtitle: Text(_formatDate(entry.redeemedAt)),
                  trailing: Text(
                    '-${entry.cost}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.danger,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} '
        '${two(d.hour)}:${two(d.minute)}';
  }
}
