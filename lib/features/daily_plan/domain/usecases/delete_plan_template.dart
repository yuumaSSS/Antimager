import '../../../../core/utils/result.dart';
import '../repositories/daily_plan_repository.dart';
import '../services/plan_reminder_service.dart';

/// Deletes a recurring series ("delete whole series"): cancels reminders for its
/// pristine future occurrences, removes those future rows, then deletes the
/// template. Past and completed occurrences are kept as history.
class DeletePlanTemplate {
  DeletePlanTemplate({
    required DailyPlanRepository repository,
    required PlanReminderService reminderService,
  })  : _repo = repository,
        _reminders = reminderService;

  final DailyPlanRepository _repo;
  final PlanReminderService _reminders;

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<Result<void>> call(String templateId, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final today = _dayOnly(at);

    final pristine =
        (await _repo.pristineFutureSeriesEntries(templateId, today))
                .valueOrNull ??
            const [];
    for (final entry in pristine) {
      await _reminders.cancel(entry.id);
    }
    await _repo.clearPristineFutureSeriesEntries(templateId, today);
    return _repo.deleteTemplate(templateId);
  }
}
