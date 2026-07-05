import '../../../../core/utils/result.dart';
import '../entities/plan_series.dart';
import '../repositories/daily_plan_repository.dart';
import 'sync_plan_streak.dart';

/// Creates or edits a recurring plan series. Edits come in three scopes
/// (mirroring a calendar app): the whole series via [update], "this and
/// following" via [splitFrom], and a single occurrence via `SavePlanEntry`
/// (which writes an override). Series changes can add/remove today's
/// occurrence, so the plan-based streak is re-synced afterwards. Reminder
/// (re)arming for the affected occurrences is layered on in a later phase.
class SavePlanSeries {
  SavePlanSeries({
    required DailyPlanRepository repository,
    SyncPlanStreak? syncStreak,
  })  : _repo = repository,
        _streakSync = syncStreak;

  final DailyPlanRepository _repo;
  final SyncPlanStreak? _streakSync;

  Future<Result<PlanSeries>> create(PlanSeriesDraft draft) =>
      _synced(_repo.addSeries(draft));

  Future<Result<PlanSeries>> update(PlanSeries series) =>
      _synced(_repo.updateSeries(series));

  /// "Edit this and following": ends [original] before [fromDate] and starts a
  /// new series ([newPart]) from [fromDate].
  Future<Result<PlanSeries>> splitFrom({
    required PlanSeries original,
    required DateTime fromDate,
    required PlanSeriesDraft newPart,
  }) =>
      _synced(_repo.splitSeries(
        original: original,
        fromDate: fromDate,
        newPart: newPart,
      ));

  Future<Result<PlanSeries>> _synced(Future<Result<PlanSeries>> op) async {
    final result = await op;
    if (result case Success()) await _streakSync?.call();
    return result;
  }
}
