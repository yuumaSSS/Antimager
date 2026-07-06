import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../daily_plan/presentation/providers/daily_plan_providers.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../domain/entities/weekly_statistics.dart';
import '../../domain/usecases/get_weekly_statistics.dart';

/// Use case provider for weekly statistics.
final getWeeklyStatisticsProvider = Provider<GetWeeklyStatistics>((ref) {
  return GetWeeklyStatistics(
    ref.watch(taskRepositoryProvider),
    ref.watch(dailyPlanRepositoryProvider),
  );
});

/// Weekly statistics, recomputed whenever the task list or today's plan
/// changes.
final weeklyStatisticsProvider =
    FutureProvider<WeeklyStatistics>((ref) async {
  ref.watch(allTasksProvider);
  final now = ref.watch(clockProvider)();
  // Recompute when today's plan changes (ticking a block, adding one, …).
  ref.watch(planEntriesProvider(DateTime(now.year, now.month, now.day)));
  final result = await ref.watch(getWeeklyStatisticsProvider)(now: now);
  return result.fold(
    (failure) => WeeklyStatistics.empty(now),
    (stats) => stats,
  );
});
