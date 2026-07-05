import '../../../../core/utils/result.dart';
import '../repositories/daily_plan_repository.dart';
import 'sync_plan_streak.dart';

/// Deletes a recurring plan series, either entirely ([all]) or from a given day
/// onward ([endFrom], i.e. "delete this and following"), then re-syncs the
/// plan-based streak (today's occurrence may have disappeared). Reminder
/// cleanup for the affected occurrences is layered on in a later phase.
class DeletePlanSeries {
  DeletePlanSeries({
    required DailyPlanRepository repository,
    SyncPlanStreak? syncStreak,
  })  : _repo = repository,
        _streakSync = syncStreak;

  final DailyPlanRepository _repo;
  final SyncPlanStreak? _streakSync;

  Future<Result<void>> all(String seriesId) async {
    final result = await _repo.deleteSeries(seriesId);
    if (result case Success()) await _streakSync?.call();
    return result;
  }

  /// Ends the series so [from] and every later occurrence disappear; earlier
  /// (including completed) days remain as history.
  Future<Result<void>> endFrom(String seriesId, DateTime from) async {
    final result =
        await _repo.endSeries(seriesId, from.subtract(const Duration(days: 1)));
    if (result case Success()) await _streakSync?.call();
    return result;
  }
}
