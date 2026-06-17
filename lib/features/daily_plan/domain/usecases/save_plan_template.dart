import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/result.dart';
import '../entities/plan_template.dart';
import '../repositories/daily_plan_repository.dart';
import '../services/plan_reminder_service.dart';
import 'materialize_plan_entries.dart';

/// Creates or updates a recurring plan template ("habit") and materialises its
/// upcoming occurrences (today .. +horizon) so they appear and their reminders
/// are armed — the recurring counterpart to `SavePlanEntry`.
///
/// Updating an existing series first discards its pristine (not done, not
/// skipped) future occurrences and cancels their reminders, then re-materialises
/// them from the new definition, leaving past and completed days as history.
class SavePlanTemplate {
  SavePlanTemplate({
    required DailyPlanRepository repository,
    required PlanReminderService reminderService,
    required MaterializePlanEntries materialize,
  })  : _repo = repository,
        _reminders = reminderService,
        _materializer = materialize;

  final DailyPlanRepository _repo;
  final PlanReminderService _reminders;
  final MaterializePlanEntries _materializer;

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<Result<PlanTemplate>> create(
    PlanTemplateDraft draft, {
    DateTime? now,
  }) async {
    final result = await _repo.addTemplate(draft);
    if (result case Success()) {
      await _materializeHorizon(now);
    }
    return result;
  }

  Future<Result<PlanTemplate>> update(
    PlanTemplate template, {
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    final today = _dayOnly(at);

    // Cancel reminders for the future rows we're about to discard.
    final pristine =
        (await _repo.pristineFutureSeriesEntries(template.id, today))
                .valueOrNull ??
            const [];
    for (final entry in pristine) {
      await _reminders.cancel(entry.id);
    }
    await _repo.clearPristineFutureSeriesEntries(template.id, today);

    final result = await _repo.updateTemplate(template);
    if (result case Success()) {
      await _materializeHorizon(now);
    }
    return result;
  }

  Future<void> _materializeHorizon(DateTime? now) async {
    final at = now ?? DateTime.now();
    final today = _dayOnly(at);
    final to =
        today.add(const Duration(days: AppConstants.planMaterializeHorizonDays));
    await _materializer(today, to, now: at);
  }
}
