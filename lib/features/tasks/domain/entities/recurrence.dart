/// How a task repeats after completion (PRD §6.1 follow-up).
///
/// The enum [index] is persisted in the database, so the order of these
/// entries must not change.
enum Recurrence {
  /// One-off task; does not repeat.
  none,

  /// Repeats every day.
  daily,

  /// Repeats every week.
  weekly,

  /// Repeats every month.
  monthly;

  bool get repeats => this != Recurrence.none;

  /// Maps a persisted index back to a [Recurrence], defaulting safely.
  static Recurrence fromIndex(int index) =>
      (index >= 0 && index < Recurrence.values.length)
          ? Recurrence.values[index]
          : Recurrence.none;

  /// Advances [from] by one period of this recurrence. Returns [from]
  /// unchanged for [none]. Month arithmetic clamps overflowing days (e.g. a
  /// Jan 31 monthly task lands on the last day of the next month).
  DateTime next(DateTime from) {
    switch (this) {
      case Recurrence.none:
        return from;
      case Recurrence.daily:
        return from.add(const Duration(days: 1));
      case Recurrence.weekly:
        return from.add(const Duration(days: 7));
      case Recurrence.monthly:
        final lastDayNextMonth = DateTime(from.year, from.month + 2, 0).day;
        final day = from.day < lastDayNextMonth ? from.day : lastDayNextMonth;
        return DateTime(
          from.year,
          from.month + 1,
          day,
          from.hour,
          from.minute,
          from.second,
        );
    }
  }
}
