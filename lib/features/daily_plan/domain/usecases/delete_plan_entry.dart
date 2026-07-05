import '../../../../core/utils/result.dart';
import '../repositories/daily_plan_repository.dart';
import '../services/plan_reminder_service.dart';
import 'sync_plan_streak.dart';

/// Deletes a plan entry and cancels its pending reminder, then re-syncs the
/// plan-based streak (removing one of today's entries changes the ratio).
class DeletePlanEntry {
  DeletePlanEntry({
    required DailyPlanRepository repository,
    required PlanReminderService reminderService,
    SyncPlanStreak? syncStreak,
  })  : _repo = repository,
        _reminders = reminderService,
        _streakSync = syncStreak;

  final DailyPlanRepository _repo;
  final PlanReminderService _reminders;
  final SyncPlanStreak? _streakSync;

  /// Removes an entry and cancels its reminder.
  Future<Result<void>> call(String id) async {
    await _reminders.cancel(id);
    final result = await _repo.deleteEntry(id);
    if (result case Success()) await _streakSync?.call();
    return result;
  }
}
