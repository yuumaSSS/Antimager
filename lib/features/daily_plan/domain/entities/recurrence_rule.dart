/// How a recurring daily-plan series repeats — a small, RRULE-aligned subset
/// (RFC 5545) chosen to cover the schedules this app cares about:
///
/// * [daily] — every `interval` days. Covers "every day" (interval 1) and
///   "every N days" (e.g. a run every 2 days).
/// * [weekly] — on the weekdays in `weekdayMask`, every `interval` weeks. Covers
///   class/work timetables ("Mon & Wed", "Mon–Fri") including biweekly classes
///   (interval 2).
/// * [monthly] — on the same day-of-month as the start, every `interval` months.
///
/// The enum [index] is what a future `PlanSeries` table will persist, so the
/// order of these entries must not change.
enum PlanFrequency { daily, weekly, monthly }

/// An immutable, framework-free recurrence definition for a daily-plan series.
///
/// Like iCalendar's RRULE, the rule owns its [startDate] (the DTSTART anchor)
/// and optional [until] bound, because the day/week/month counting is measured
/// from the start. Time-of-day is *not* part of the rule — a series stores its
/// start/end minutes separately as content; the rule only answers "does this
/// calendar date have an occurrence?".
class RecurrenceRule {
  const RecurrenceRule({
    required this.frequency,
    this.interval = 1,
    this.weekdayMask = 0,
    required this.startDate,
    this.until,
  });

  final PlanFrequency frequency;

  /// Repeat every `interval` periods (days/weeks/months). Always >= 1 for a
  /// valid rule.
  final int interval;

  /// For [PlanFrequency.weekly]: bitmask of weekdays the series occurs on, where
  /// bit `i` set means weekday `i + 1` (Monday = bit 0 … Sunday = bit 6).
  /// Ignored for daily/monthly.
  final int weekdayMask;

  /// First day the series can occur (the anchor for all counting). Compared
  /// date-only; any time component is ignored.
  final DateTime startDate;

  /// Optional inclusive last day. `null` repeats forever. Compared date-only.
  final DateTime? until;

  RecurrenceRule copyWith({
    PlanFrequency? frequency,
    int? interval,
    int? weekdayMask,
    DateTime? startDate,
    DateTime? Function()? until,
  }) {
    return RecurrenceRule(
      frequency: frequency ?? this.frequency,
      interval: interval ?? this.interval,
      weekdayMask: weekdayMask ?? this.weekdayMask,
      startDate: startDate ?? this.startDate,
      until: until != null ? until() : this.until,
    );
  }

  /// Validates the rule, returning a human-readable error message, or `null`
  /// when it is well-formed. Kept here so callers (repository, use case, tests)
  /// share one definition of "valid".
  String? validate() {
    if (interval < 1) return 'Repeat interval must be at least 1.';
    if (frequency == PlanFrequency.weekly && weekdayMask == 0) {
      return 'Pick at least one weekday.';
    }
    final end = until;
    if (end != null && _dateOnly(end).isBefore(_dateOnly(startDate))) {
      return 'End date must be on or after the start date.';
    }
    return null;
  }

  /// The set of weekdays (1 = Mon … 7 = Sun) encoded in [weekdayMask].
  Set<int> get weekdays => weekdaysFromMask(weekdayMask);

  /// Builds a [weekdayMask] from a set of weekdays (1 = Mon … 7 = Sun); other
  /// values are ignored.
  static int maskFromWeekdays(Iterable<int> weekdays) {
    var mask = 0;
    for (final wd in weekdays) {
      if (wd >= 1 && wd <= 7) mask |= 1 << (wd - 1);
    }
    return mask;
  }

  /// Decodes a [weekdayMask] into its set of weekdays (1 = Mon … 7 = Sun).
  static Set<int> weekdaysFromMask(int mask) => {
        for (var i = 0; i < 7; i++)
          if (mask & (1 << i) != 0) i + 1,
      };

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  bool operator ==(Object other) =>
      other is RecurrenceRule &&
      other.frequency == frequency &&
      other.interval == interval &&
      other.weekdayMask == weekdayMask &&
      _dateOnly(other.startDate) == _dateOnly(startDate) &&
      _nullableDateEquals(other.until, until);

  @override
  int get hashCode => Object.hash(
        frequency,
        interval,
        weekdayMask,
        _dateOnly(startDate),
        until == null ? null : _dateOnly(until!),
      );

  static bool _nullableDateEquals(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == b;
    return _dateOnly(a) == _dateOnly(b);
  }
}
