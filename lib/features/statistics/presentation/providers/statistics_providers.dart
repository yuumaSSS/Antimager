import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../domain/entities/weekly_statistics.dart';
import '../../domain/usecases/get_weekly_statistics.dart';

/// Use case provider for weekly statistics.
final getWeeklyStatisticsProvider = Provider<GetWeeklyStatistics>((ref) {
  return GetWeeklyStatistics(ref.watch(taskRepositoryProvider));
});

/// Weekly statistics, recomputed whenever the task list changes.
final weeklyStatisticsProvider =
    FutureProvider<WeeklyStatistics>((ref) async {
  // Recompute when tasks change (e.g. a completion lands in history).
  ref.watch(allTasksProvider);
  final now = ref.watch(clockProvider)();
  final result = await ref.watch(getWeeklyStatisticsProvider)(now: now);
  return result.fold(
    (failure) => WeeklyStatistics.empty(now),
    (stats) => stats,
  );
});
