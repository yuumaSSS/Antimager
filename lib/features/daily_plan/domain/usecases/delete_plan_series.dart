import '../../../../core/utils/result.dart';
import '../repositories/daily_plan_repository.dart';

/// Deletes a recurring plan series, either entirely ([all]) or from a given day
/// onward ([endFrom], i.e. "delete this and following"). Reminder cleanup for
/// the affected occurrences is layered on in a later phase.
class DeletePlanSeries {
  DeletePlanSeries({required DailyPlanRepository repository})
      : _repo = repository;

  final DailyPlanRepository _repo;

  Future<Result<void>> all(String seriesId) => _repo.deleteSeries(seriesId);

  /// Ends the series so [from] and every later occurrence disappear; earlier
  /// (including completed) days remain as history.
  Future<Result<void>> endFrom(String seriesId, DateTime from) =>
      _repo.endSeries(seriesId, from.subtract(const Duration(days: 1)));
}
