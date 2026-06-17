import '../entities/plan_recurrence.dart';
import '../entities/plan_template.dart';

/// Pure schedule logic for recurring plan templates: decides whether a template
/// occurs on a given day and enumerates its occurrences over a range. Kept
/// framework-free and side-effect-free so it can be unit-tested in isolation.
class PlanRecurrenceService {
  const PlanRecurrenceService();

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Whether [template] generates an occurrence on [day] (date-only).
  ///
  /// The day must be inactive-free, within `[startDate, endDate]`, and satisfy
  /// the recurrence rule.
  bool matches(PlanTemplate template, DateTime day) {
    if (!template.active) return false;
    final d = _dayOnly(day);
    final start = _dayOnly(template.startDate);
    if (d.isBefore(start)) return false;
    final end = template.endDate;
    if (end != null && d.isAfter(_dayOnly(end))) return false;

    switch (template.recurrence) {
      case PlanRecurrence.daily:
        return true;
      case PlanRecurrence.weekly:
        // bit (weekday-1): Mon=bit0 … Sun=bit6.
        return (template.weekdayMask & (1 << (d.weekday - 1))) != 0;
      case PlanRecurrence.everyNDays:
        final interval = template.intervalDays < 1 ? 1 : template.intervalDays;
        return d.difference(start).inDays % interval == 0;
    }
  }

  /// All occurrence days of [template] within `[fromDay, toDay]` (inclusive),
  /// in ascending order.
  List<DateTime> occurrences(
    PlanTemplate template,
    DateTime fromDay,
    DateTime toDay,
  ) {
    final from = _dayOnly(fromDay);
    final to = _dayOnly(toDay);
    final result = <DateTime>[];
    for (var d = from; !d.isAfter(to); d = d.add(const Duration(days: 1))) {
      if (matches(template, d)) result.add(d);
    }
    return result;
  }
}
