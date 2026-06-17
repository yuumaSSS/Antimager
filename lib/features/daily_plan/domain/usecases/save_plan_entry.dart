import '../../../../core/utils/result.dart';
import '../entities/plan_entry.dart';
import '../repositories/daily_plan_repository.dart';
import '../services/plan_reminder_service.dart';

/// Creates or updates a plan entry and (re)schedules its reminder — the
/// counterpart to `CreateTask`/`UpdateTask` for the daily plan.
class SavePlanEntry {
  SavePlanEntry({
    required DailyPlanRepository repository,
    required PlanReminderService reminderService,
  })  : _repo = repository,
        _reminders = reminderService;

  final DailyPlanRepository _repo;
  final PlanReminderService _reminders;

  Future<Result<PlanEntry>> create(PlanEntryDraft draft) async {
    final result = await _repo.addEntry(draft);
    if (result case Success(:final value)) {
      await _reminders.sync(value);
    }
    return result;
  }

  Future<Result<PlanEntry>> update(PlanEntry entry) async {
    // Editing an entry re-opens its reminder so the new time can fire again.
    final reset = entry.copyWith(reminderFired: false);
    final result = await _repo.updateEntry(reset);
    if (result case Success(:final value)) {
      await _reminders.sync(value);
    }
    return result;
  }
}
