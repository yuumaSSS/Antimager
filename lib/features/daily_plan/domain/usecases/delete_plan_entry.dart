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
  Future<Result<void>> call(String id) async {
    await _reminders.cancel(id);
    return _repo.deleteEntry(id);
  }
}
