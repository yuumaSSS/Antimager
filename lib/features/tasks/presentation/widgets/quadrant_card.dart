import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../domain/entities/quadrant.dart';
import '../quadrant_ui.dart';

/// A single Eisenhower quadrant tile on the board, showing its accent color,
/// label and the count of active tasks.
class QuadrantCard extends StatelessWidget {
  const QuadrantCard({
    super.key,
    required this.quadrant,
    required this.count,
    required this.onTap,
  });

  final Quadrant quadrant;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final accent = AppColors.forQuadrant(quadrant);

    return DepthCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(quadrant.icon, color: accent, size: 26),
              const Spacer(),
              Text(
                '$count',
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(quadrant.label(l), style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            quadrant.subtitle(l),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
