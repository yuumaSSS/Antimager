import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/daily_plan_providers.dart';

/// A horizontal week strip for picking the plan day. Shows the Mon–Sun week of
/// the selected date with prev/next-week chevrons; the selected day is a filled
/// pill and today is marked with a dot.
class PlanDateStrip extends ConsumerWidget {
  const PlanDateStrip({super.key});

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedPlanDateProvider);
    final today = _dayOnly(ref.watch(clockProvider)());
    // Monday of the selected date's week.
    final monday = selected.subtract(Duration(days: selected.weekday - 1));

    // A plan can only be for today or later; clamp navigation to [today, …).
    void select(DateTime d) {
      final day = _dayOnly(d);
      ref.read(selectedPlanDateProvider.notifier).state = day.isBefore(today)
          ? today
          : day;
    }

    // Disable the prev-week arrow once the visible week is the current one.
    final canGoBack = monday.isAfter(today);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: canGoBack
                ? () => select(selected.subtract(const Duration(days: 7)))
                : null,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 7; i++)
                  _DayPill(
                    date: monday.add(Duration(days: i)),
                    selected:
                        _dayOnly(monday.add(Duration(days: i))) ==
                        _dayOnly(selected),
                    isToday: _dayOnly(monday.add(Duration(days: i))) == today,
                    // Past days can't hold a plan.
                    enabled: !_dayOnly(
                      monday.add(Duration(days: i)),
                    ).isBefore(today),
                    onTap: select,
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: () => select(selected.add(const Duration(days: 7))),
          ),
        ],
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.date,
    required this.selected,
    required this.isToday,
    required this.enabled,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool isToday;
  final bool enabled;
  final ValueChanged<DateTime> onTap;

  static const _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final fg = !enabled
        ? theme.colorScheme.onSurface.withValues(alpha: 0.3)
        : selected
        ? Colors.white
        : theme.colorScheme.onSurface;

    return GestureDetector(
      onTap: enabled ? () => onTap(date) : null,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _weekdayLetters[date.weekday - 1],
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? primary : Colors.transparent,
                shape: BoxShape.circle,
                border: isToday && !selected
                    ? Border.all(color: primary, width: 1.5)
                    : null,
              ),
              child: Text(
                '${date.day}',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
