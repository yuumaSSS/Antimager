import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../domain/entities/plan_entry.dart';
import '../plan_palette.dart';

/// A single timeline row for a plan entry: a time gutter, a connecting rail with
/// a coloured dot, and a frosted card with the title, optional note and a
/// done toggle. Designed to read like a vertical schedule.
class PlanEntryCard extends StatelessWidget {
  const PlanEntryCard({
    super.key,
    required this.entry,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
    required this.onToggleDone,
    this.onDoubleTap,
    this.onLongPress,
  });

  final PlanEntry entry;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;
  final VoidCallback onToggleDone;

  /// Double-tap action (open the entry's link); omitted when it has none.
  final VoidCallback? onDoubleTap;

  /// Long-press action (e.g. open the entry's location in the maps app);
  /// omitted when the entry has nothing to act on.
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = PlanPalette.at(entry.colorIndex);
    final muted = theme.colorScheme.onSurfaceVariant;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 52,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMinuteOfDay(entry.startMinute),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: entry.done ? muted : theme.colorScheme.onSurface,
                    ),
                  ),
                  if (entry.endMinute != null)
                    Text(
                      formatMinuteOfDay(entry.endMinute!),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 26,
            child: Column(
              children: [
                _RailSegment(filled: !isFirst, color: color, height: 14),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: entry.done ? color : theme.colorScheme.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 3),
                  ),
                ),
                Expanded(child: _RailSegment(filled: !isLast, color: color)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: DepthCard(
                onTap: onTap,
                onDoubleTap: onDoubleTap,
                onLongPress: onLongPress,
                borderColor: color,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  entry.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    decoration: entry.done
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: entry.done ? muted : null,
                                  ),
                                ),
                              ),
                              if (entry.isRecurring) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.repeat_rounded,
                                  size: 15,
                                  color: color,
                                ),
                              ],
                            ],
                          ),
                          if (entry.note != null && entry.note!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              entry.note!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: muted),
                            ),
                          ],
                          if (entry.location != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.place_rounded,
                                    size: 13, color: color),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    entry.location!.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(color: muted),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (entry.link != null &&
                              entry.link!.trim().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.link_rounded,
                                    size: 13, color: color),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    entry.link!.trim(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(color: muted),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton(
                      onPressed: onToggleDone,
                      tooltip: null,
                      icon: Icon(
                        entry.done
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: entry.done ? color : muted,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A piece of the vertical timeline rail; faded when there's no neighbour.
class _RailSegment extends StatelessWidget {
  const _RailSegment({required this.filled, required this.color, this.height});

  final bool filled;
  final Color color;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2,
      height: height,
      color: filled ? color.withValues(alpha: 0.35) : Colors.transparent,
    );
  }
}
