import '../../../../core/database/app_database.dart';
import '../../domain/entities/plan_series.dart';
import '../../domain/entities/recurrence_rule.dart';

/// Translates between Drift rows and the [PlanSeries] domain entity, packing and
/// unpacking the [RecurrenceRule] from the flat schedule columns.
extension PlanSeriesRowMapper on PlanSeriesRow {
  PlanSeries toDomain() => PlanSeries(
        id: id,
        startMinute: startMinute,
        endMinute: endMinute,
        title: title,
        note: note,
        colorIndex: colorIndex,
        rule: RecurrenceRule(
          frequency: _frequencyFromIndex(frequency),
          interval: interval,
          weekdayMask: weekdayMask,
          startDate: startDate,
          until: untilDate,
        ),
        active: active,
        createdAt: createdAt,
      );
}

extension PlanSeriesDomainMapper on PlanSeries {
  PlanSeriesRow toRow() => PlanSeriesRow(
        id: id,
        startMinute: startMinute,
        endMinute: endMinute,
        title: title,
        note: note,
        colorIndex: colorIndex,
        frequency: rule.frequency.index,
        interval: rule.interval,
        weekdayMask: rule.weekdayMask,
        startDate: rule.startDate,
        untilDate: rule.until,
        active: active,
        createdAt: createdAt,
      );
}

PlanFrequency _frequencyFromIndex(int index) =>
    (index >= 0 && index < PlanFrequency.values.length)
        ? PlanFrequency.values[index]
        : PlanFrequency.daily;
