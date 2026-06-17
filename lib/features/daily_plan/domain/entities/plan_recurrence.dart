/// How a recurring daily-plan template ("habit") repeats.
///
/// The enum [index] is persisted in the database (`PlanTemplates.recurrence`),
/// so the order of these entries must not change.
enum PlanRecurrence {
  /// Occurs every day within the series bounds.
  daily,

  /// Occurs on specific weekdays each week (see `PlanTemplate.weekdayMask`).
  weekly,

  /// Occurs every N days counted from the series start (see `intervalDays`).
  everyNDays;

  /// Maps a persisted index back to a [PlanRecurrence], defaulting safely.
  static PlanRecurrence fromIndex(int index) =>
      (index >= 0 && index < PlanRecurrence.values.length)
          ? PlanRecurrence.values[index]
          : PlanRecurrence.daily;
}
