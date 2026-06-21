import '../entities/recurrence_rule.dart';

/// Pure, stateless expansion of a [RecurrenceRule] into the calendar dates it
/// occurs on. This is the single source of truth for "when does a recurring
/// plan happen?" — there is **no materialisation** into the database. The daily
/// plan computes a day's recurring entries on read by calling [occursOn] (and
/// reminders are armed for a window via [occurrencesBetween]).
///
/// Everything works on date-only values (year/month/day); the time-of-day of
/// the inputs is ignored and outputs are local midnights. Working at day
/// granularity keeps the maths free of daylight-saving and timezone hazards —
/// the buggy class of issues the previous design suffered from.
class PlanRecurrenceService {
  const PlanRecurrenceService();

  /// Whether the series defined by [rule] has an occurrence on [date].
  bool occursOn(RecurrenceRule rule, DateTime date) {
    final d = _dateOnly(date);
    final start = _dateOnly(rule.startDate);
    if (d.isBefore(start)) return false;
    final until = rule.until == null ? null : _dateOnly(rule.until!);
    if (until != null && d.isAfter(until)) return false;
    if (rule.interval < 1) return false;

    return switch (rule.frequency) {
      PlanFrequency.daily => _matchesDaily(rule, start, d),
      PlanFrequency.weekly => _matchesWeekly(rule, start, d),
      PlanFrequency.monthly => _matchesMonthly(rule, start, d),
    };
  }

  /// All occurrence dates of [rule] within the inclusive range `[from, to]`,
  /// ascending. Returns an empty list when the range doesn't overlap the series
  /// (e.g. entirely before [RecurrenceRule.startDate] or after its `until`).
  ///
  /// Iterates day by day — callers pass small windows (a single day, a week
  /// strip, or the reminder horizon), so this stays cheap and obviously
  /// correct.
  List<DateTime> occurrencesBetween(
    RecurrenceRule rule,
    DateTime from,
    DateTime to,
  ) {
    final start = _dateOnly(rule.startDate);
    final until = rule.until == null ? null : _dateOnly(rule.until!);

    var rangeStart = _maxDate(_dateOnly(from), start);
    var rangeEnd = _dateOnly(to);
    if (until != null) rangeEnd = _minDate(rangeEnd, until);
    if (rangeStart.isAfter(rangeEnd)) return const [];

    final result = <DateTime>[];
    final totalDays = _epochDay(rangeEnd) - _epochDay(rangeStart);
    for (var i = 0; i <= totalDays; i++) {
      final d = DateTime(rangeStart.year, rangeStart.month, rangeStart.day + i);
      if (occursOn(rule, d)) result.add(d);
    }
    return result;
  }

  /// The first occurrence on or after [date], or `null` if the series has ended
  /// (past its `until`) with none left. Handy for arming the next reminder.
  DateTime? nextOccurrenceOnOrAfter(RecurrenceRule rule, DateTime date) {
    final start = _dateOnly(rule.startDate);
    var d = _maxDate(_dateOnly(date), start);
    final until = rule.until == null ? null : _dateOnly(rule.until!);
    if (until != null && d.isAfter(until)) return null;

    // An occurrence is guaranteed within one period of any date in range; the
    // slack absorbs month-length variance.
    final maxScan = switch (rule.frequency) {
      PlanFrequency.daily => rule.interval + 1,
      PlanFrequency.weekly => rule.interval * 7 + 7,
      PlanFrequency.monthly => rule.interval * 31 + 31,
    };
    for (var i = 0; i <= maxScan; i++) {
      final cand = DateTime(d.year, d.month, d.day + i);
      if (until != null && cand.isAfter(until)) return null;
      if (occursOn(rule, cand)) return cand;
    }
    return null;
  }

  // ---- frequency matchers (inputs already date-only and within bounds) ----

  bool _matchesDaily(RecurrenceRule rule, DateTime start, DateTime d) {
    final days = _epochDay(d) - _epochDay(start);
    return days % rule.interval == 0;
  }

  bool _matchesWeekly(RecurrenceRule rule, DateTime start, DateTime d) {
    if ((rule.weekdayMask & (1 << (d.weekday - 1))) == 0) return false;
    // Count whole weeks between the Monday of each date's week (WKST = Monday).
    final startMonday = _epochDay(start) - (start.weekday - 1);
    final dMonday = _epochDay(d) - (d.weekday - 1);
    final weeks = (dMonday - startMonday) ~/ 7;
    return weeks >= 0 && weeks % rule.interval == 0;
  }

  bool _matchesMonthly(RecurrenceRule rule, DateTime start, DateTime d) {
    final months = (d.year - start.year) * 12 + (d.month - start.month);
    if (months < 0 || months % rule.interval != 0) return false;
    // Clamp the anchor day to the target month's length so e.g. a series
    // starting on the 31st still occurs (on the 28th/30th) in shorter months.
    final target = start.day <= _daysInMonth(d.year, d.month)
        ? start.day
        : _daysInMonth(d.year, d.month);
    return d.day == target;
  }

  // ---- date helpers (DST-safe: counting uses UTC-based day numbers) ----

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Whole-day number since the Unix epoch, computed in UTC so it never shifts
  /// across daylight-saving boundaries.
  static int _epochDay(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  static int _daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  static DateTime _maxDate(DateTime a, DateTime b) =>
      a.isAfter(b) ? a : b;

  static DateTime _minDate(DateTime a, DateTime b) =>
      a.isBefore(b) ? a : b;
}
