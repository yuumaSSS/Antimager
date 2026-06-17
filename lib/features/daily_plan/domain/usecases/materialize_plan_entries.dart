import '../../../../core/utils/result.dart';
import '../entities/plan_entry.dart';
import '../repositories/daily_plan_repository.dart';
import '../services/plan_reminder_service.dart';

/// Generates the concrete `PlanEntries` rows for active recurring templates over
/// a day range, then arms a reminder for each freshly created occurrence. This
/// is what turns a "habit" definition into real, reminder-bearing entries.
///
/// Idempotent: materialisation only inserts a row when none exists for a
/// `(template, day)`, so calling this repeatedly (on day change, on app start,
/// from the background poller) never duplicates or clobbers edited rows.
class MaterializePlanEntries {
  MaterializePlanEntries({
    required DailyPlanRepository repository,
    required PlanReminderService reminderService,
  })  : _repo = repository,
        _reminders = reminderService;

  final DailyPlanRepository _repo;
  final PlanReminderService _reminders;

  Future<Result<List<PlanEntry>>> call(
    DateTime fromDay,
    DateTime toDay, {
    DateTime? now,
  }) async {
    final result = await _repo.materializeForRange(fromDay, toDay);
    if (result case Success(:final value)) {
      for (final entry in value) {
        await _reminders.sync(entry, now: now);
      }
    }
    return result;
  }
}
