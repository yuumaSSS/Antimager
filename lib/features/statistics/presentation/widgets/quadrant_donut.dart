import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../tasks/domain/entities/quadrant.dart';
import '../../../tasks/presentation/quadrant_ui.dart';

/// Donut chart of completed-task distribution across quadrants (PRD §6.8).
class QuadrantDonut extends StatelessWidget {
  const QuadrantDonut({super.key, required this.distribution});

  final Map<Quadrant, int> distribution;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final total = distribution.values.fold<int>(0, (a, b) => a + b);

    if (total == 0) {
      return SizedBox(
        height: 160,
        child: Center(
          child: Text(
            l.distributionEmpty,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    return Row(
      children: [
        SizedBox(
          height: 160,
          width: 160,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 40,
              sectionsSpace: 2,
              sections: [
                for (final q in Quadrant.values)
                  if ((distribution[q] ?? 0) > 0)
                    PieChartSectionData(
                      value: distribution[q]!.toDouble(),
                      color: AppColors.forQuadrant(q),
                      title: '${distribution[q]}',
                      radius: 42,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final q in Quadrant.values)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.forQuadrant(q),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          q.label(l),
                          style: Theme.of(context).textTheme.bodyMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text('${distribution[q] ?? 0}'),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
