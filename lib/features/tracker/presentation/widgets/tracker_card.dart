import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../domain/entities/tracker.dart';
import '../tracker_category_ui.dart';
import '../tracker_format.dart';

/// A glassy list card showing a tracker's category, progress bar and totals,
/// with a quick "log progress" button. Tapping opens the detail screen.
class TrackerCard extends StatelessWidget {
  const TrackerCard({
    super.key,
    required this.tracker,
    required this.onTap,
    required this.onQuickLog,
  });

  final Tracker tracker;
  final VoidCallback onTap;
  final VoidCallback onQuickLog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final accent = tracker.category.color;
    final progress = tracker.progress;
    final unit = tracker.unit == null ? '' : ' ${tracker.unit}';

    final totals = tracker.hasTarget
        ? '${formatTrackerAmount(tracker.current)} / '
            '${formatTrackerAmount(tracker.target!)}$unit'
        : '${formatTrackerAmount(tracker.current)}$unit';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: DepthCard(
        onTap: onTap,
        borderColor: accent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(tracker.category.icon, color: accent),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tracker.title,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        tracker.category.label(l),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (tracker.isComplete)
                  Icon(Icons.emoji_events_rounded, color: accent)
                else
                  IconButton.filledTonal(
                    onPressed: onQuickLog,
                    tooltip: l.trackerLogProgress,
                    icon: const Icon(Icons.add_rounded),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (progress != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: accent.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(accent),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(totals, style: theme.textTheme.bodyMedium),
                if (progress != null)
                  Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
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
