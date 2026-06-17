import '../../../../core/utils/result.dart';
import '../repositories/daily_plan_repository.dart';
import '../services/plan_reminder_service.dart';

/// Deletes a plan entry and cancels its pending reminder.
class DeletePlanEntry {
  DeletePlanEntry({
    required DailyPlanRepository repository,
    required PlanReminderService reminderService,
  })  : _repo = repository,
        _reminders = reminderService;

  final DailyPlanRepository _repo;
  final PlanReminderService _reminders;

  /// Removes an entry and cancels its reminder.
  ///
  /// When [skipOnly] is true the row is tombstoned instead of hard-deleted —
  /// used to drop a single occurrence of a recurring series ("this day only")
  /// without the series re-materialising it.
  Future<Result<void>> call(String id, {bool skipOnly = false}) async {
    await _reminders.cancel(id);
    return skipOnly ? _repo.skipEntry(id) : _repo.deleteEntry(id);
  }
}
