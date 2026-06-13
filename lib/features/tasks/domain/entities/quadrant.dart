/// The four quadrants of the Eisenhower Matrix (PRD §6.1).
///
/// The enum [index] is the value persisted in the database, so the order of
/// these entries must not change.
enum Quadrant {
  /// Q1 — Important & Urgent.
  doFirst,

  /// Q2 — Important & Not Urgent.
  schedule,

  /// Q3 — Not Important & Urgent.
  delegate,

  /// Q4 — Not Important & Not Urgent.
  eliminate;

  /// Whether tasks in this quadrant are considered important.
  bool get isImportant => this == doFirst || this == schedule;

  /// Whether tasks in this quadrant are considered urgent.
  bool get isUrgent => this == doFirst || this == delegate;

  /// Maps a persisted index back to a [Quadrant], defaulting safely.
  static Quadrant fromIndex(int index) =>
      (index >= 0 && index < Quadrant.values.length)
          ? Quadrant.values[index]
          : Quadrant.doFirst;
}
