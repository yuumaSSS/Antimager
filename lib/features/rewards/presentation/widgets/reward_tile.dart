import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../domain/entities/reward.dart';

/// A reward card showing cost, affordability and a redeem button (PRD §6.3).
class RewardTile extends StatelessWidget {
  const RewardTile({
    super.key,
    required this.reward,
    required this.totalPoints,
    required this.onRedeem,
    required this.onEdit,
    required this.onDelete,
  });

  final Reward reward;
  final int totalPoints;
  final VoidCallback onRedeem;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final affordable = reward.isAffordableWith(totalPoints);
    final shortfall = reward.shortfallFrom(totalPoints);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GestureDetector(
        onLongPress: onEdit,
        child: DepthCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(reward.name, style: theme.textTheme.titleMedium),
                  ),
                  const Icon(Icons.star_rounded,
                      size: 18, color: AppColors.accent),
                  const SizedBox(width: 2),
                  Text('${reward.cost}',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: AppColors.accent)),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded),
                    tooltip: l.edit,
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEdit();
                      } else if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_rounded, size: 20),
                            const SizedBox(width: AppSpacing.md),
                            Text(l.edit),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline_rounded, size: 20),
                            const SizedBox(width: AppSpacing.md),
                            Text(l.delete),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (reward.description != null &&
                  reward.description!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(reward.description!, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: AppSpacing.md),
              DepthButton(
                label: affordable ? l.redeem : l.needMore(shortfall),
                color: affordable ? AppColors.success : null,
                onPressed: affordable ? onRedeem : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
