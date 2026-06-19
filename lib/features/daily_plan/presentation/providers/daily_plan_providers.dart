import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../data/repositories/daily_plan_repository_impl.dart';
import '../../domain/entities/plan_entry.dart';
import '../../domain/repositories/daily_plan_repository.dart';
import '../../domain/services/plan_reminder_service.dart';
import '../../domain/usecases/delete_plan_entry.dart';
import '../../domain/usecases/delete_plan_series.dart';
import '../../domain/usecases/rearm_plan_reminders.dart';
import '../../domain/usecases/save_plan_entry.dart';
import '../../domain/usecases/save_plan_series.dart';
import '../../domain/usecases/set_plan_entry_done.dart';

/// The daily-plan repository, wired to the shared database.
final dailyPlanRepositoryProvider = Provider<DailyPlanRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DailyPlanRepositoryImpl(db.dailyPlanDao);
});

/// Schedules/cancels the "10 minutes before" reminder for plan entries.
final planReminderServiceProvider = Provider<PlanReminderService>((ref) {
  return PlanReminderService(ref.watch(notificationSchedulerProvider));
});

// ---- Use cases ----

final savePlanEntryProvider = Provider<SavePlanEntry>((ref) {
  return SavePlanEntry(
    repository: ref.watch(dailyPlanRepositoryProvider),
    reminderService: ref.watch(planReminderServiceProvider),
  );
});

final deletePlanEntryProvider = Provider<DeletePlanEntry>((ref) {
  return DeletePlanEntry(
    repository: ref.watch(dailyPlanRepositoryProvider),
    reminderService: ref.watch(planReminderServiceProvider),
  );
});

final setPlanEntryDoneProvider = Provider<SetPlanEntryDone>((ref) {
  return SetPlanEntryDone(
    repository: ref.watch(dailyPlanRepositoryProvider),
    reminderService: ref.watch(planReminderServiceProvider),
  );
});

final rearmPlanRemindersProvider = Provider<RearmPlanReminders>((ref) {
  return RearmPlanReminders(
    repository: ref.watch(dailyPlanRepositoryProvider),
    reminderService: ref.watch(planReminderServiceProvider),
  );
});

final savePlanSeriesProvider = Provider<SavePlanSeries>((ref) {
  return SavePlanSeries(repository: ref.watch(dailyPlanRepositoryProvider));
});

final deletePlanSeriesProvider = Provider<DeletePlanSeries>((ref) {
  return DeletePlanSeries(repository: ref.watch(dailyPlanRepositoryProvider));
});

/// The active recurring series (for surfacing habits in the UI / context).
final activeSeriesProvider = StreamProvider((ref) {
  return ref.watch(dailyPlanRepositoryProvider).watchActiveSeries();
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
