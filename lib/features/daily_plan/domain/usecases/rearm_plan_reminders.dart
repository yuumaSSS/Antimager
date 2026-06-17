import '../repositories/daily_plan_repository.dart';
import '../services/plan_reminder_service.dart';

/// Re-arms plan-entry reminders on app start (mirrors `RearmReminders` for
/// tasks). In-app timers don't survive process death, so every still-future
/// reminder of today's and upcoming entries is re-scheduled at launch.
class RearmPlanReminders {
  RearmPlanReminders({
    required DailyPlanRepository repository,
    required PlanReminderService reminderService,
  })  : _repo = repository,
        _reminders = reminderService;

  final DailyPlanRepository _repo;
  final PlanReminderService _reminders;

  Future<void> call({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final today = DateTime(at.year, at.month, at.day);
    final entries = (await _repo.upcomingEntries(today)).valueOrNull ?? const [];
    for (final entry in entries) {
      await _reminders.sync(entry, now: at);
    }
  }
}
