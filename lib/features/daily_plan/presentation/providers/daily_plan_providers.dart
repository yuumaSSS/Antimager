import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/daily_plan_repository_impl.dart';
import '../../domain/entities/plan_entry.dart';
import '../../domain/repositories/daily_plan_repository.dart';

/// The daily-plan repository, wired to the shared database.
final dailyPlanRepositoryProvider = Provider<DailyPlanRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DailyPlanRepositoryImpl(db.dailyPlanDao);
});

/// The plan day currently shown on the Daily Plan screen (date-only). Defaults
/// to today from the [clockProvider].
final selectedPlanDateProvider = StateProvider<DateTime>((ref) {
  final now = ref.watch(clockProvider)();
  return DateTime(now.year, now.month, now.day);
});

/// A day's plan entries, ordered by start time (family keyed by date).
final planEntriesProvider =
    StreamProvider.family<List<PlanEntry>, DateTime>((ref, date) {
  return ref.watch(dailyPlanRepositoryProvider).watchEntriesForDate(date);
});
