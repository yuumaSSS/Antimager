import '../../../../core/utils/result.dart';
import '../entities/plan_series.dart';
import '../repositories/daily_plan_repository.dart';

/// Creates or edits a recurring plan series. Edits come in three scopes
/// (mirroring a calendar app): the whole series via [update], "this and
/// following" via [splitFrom], and a single occurrence via `SavePlanEntry`
/// (which writes an override). Reminder (re)arming for the affected
/// occurrences is layered on in a later phase.
class SavePlanSeries {
  SavePlanSeries({required DailyPlanRepository repository}) : _repo = repository;

  final DailyPlanRepository _repo;

  Future<Result<PlanSeries>> create(PlanSeriesDraft draft) =>
      _repo.addSeries(draft);

  Future<Result<PlanSeries>> update(PlanSeries series) =>
      _repo.updateSeries(series);

  /// "Edit this and following": ends [original] before [fromDate] and starts a
  /// new series ([newPart]) from [fromDate].
  Future<Result<PlanSeries>> splitFrom({
    required PlanSeries original,
    required DateTime fromDate,
    required PlanSeriesDraft newPart,
  }) =>
      _repo.splitSeries(
        original: original,
        fromDate: fromDate,
        newPart: newPart,
      );
}
