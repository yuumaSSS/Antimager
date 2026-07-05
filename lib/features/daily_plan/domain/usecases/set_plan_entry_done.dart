import '../../../../core/utils/result.dart';
import '../repositories/daily_plan_repository.dart';
import '../services/plan_reminder_service.dart';
import 'sync_plan_streak.dart';

/// Toggles a plan entry's done state, cancelling its reminder when completed and
/// re-scheduling it when re-opened, then re-syncs the plan-based streak.
class SetPlanEntryDone {
  SetPlanEntryDone({
    required DailyPlanRepository repository,
    required PlanReminderService reminderService,
    SyncPlanStreak? syncStreak,
  })  : _repo = repository,
        _reminders = reminderService,
        _streakSync = syncStreak;

  final DailyPlanRepository _repo;
  final PlanReminderService _reminders;
  final SyncPlanStreak? _streakSync;

  Future<Result<void>> call(String id, bool done) async {
    final result = await _repo.setDone(id, done);
    if (result case FailureResult()) return result;

    final entry = (await _repo.getEntry(id)).valueOrNull;
    if (entry != null) await _reminders.sync(entry);
    await _streakSync?.call();
    return result;
  }
}
