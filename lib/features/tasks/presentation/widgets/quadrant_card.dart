import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../domain/entities/quadrant.dart';
import '../quadrant_ui.dart';

/// A single Eisenhower quadrant tile on the board, showing its semantic accent
/// badge, label, subtitle and active task count.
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
    final dark = theme.brightness == Brightness.dark;
    final l = AppLocalizations.of(context);
    final accent = AppColors.forQuadrant(quadrant);

    return DepthCard(
      onTap: onTap,
      borderColor: accent,
      color: accent.withValues(alpha: dark ? 0.08 : 0.045),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: dark ? 0.22 : 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(quadrant.icon, color: accent, size: 22),
              ),
              const Spacer(),
              Text(
                '$count',
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            quadrant.label(l),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            quadrant.subtitle(l),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
