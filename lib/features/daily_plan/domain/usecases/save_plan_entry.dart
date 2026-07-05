import '../../../../core/utils/result.dart';
import '../entities/plan_entry.dart';
import '../repositories/daily_plan_repository.dart';
import '../services/plan_reminder_service.dart';
import 'sync_plan_streak.dart';

/// Creates or updates a plan entry and (re)schedules its reminder — the
/// counterpart to `CreateTask`/`UpdateTask` for the daily plan. Also re-syncs
/// the plan-based streak, since adding/editing today's entries changes the
/// day's completion ratio.
class SavePlanEntry {
  SavePlanEntry({
    required DailyPlanRepository repository,
    required PlanReminderService reminderService,
    SyncPlanStreak? syncStreak,
  })  : _repo = repository,
        _reminders = reminderService,
        _streakSync = syncStreak;

  final DailyPlanRepository _repo;
  final PlanReminderService _reminders;
  final SyncPlanStreak? _streakSync;

  Future<Result<PlanEntry>> create(PlanEntryDraft draft) async {
    final result = await _repo.addEntry(draft);
    if (result case Success(:final value)) {
      await _reminders.sync(value);
      await _streakSync?.call();
    }
    return result;
  }

  Future<Result<PlanEntry>> update(PlanEntry entry) async {
    // Editing an entry re-opens its reminder so the new time can fire again.
    final reset = entry.copyWith(reminderFired: false);
    final result = await _repo.updateEntry(reset);
    if (result case Success(:final value)) {
      await _reminders.sync(value);
      await _streakSync?.call();
    }
    return result;
  }
}
