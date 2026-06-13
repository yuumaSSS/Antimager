/// Lifecycle status of a task (PRD §6.1).
///
/// The enum [index] is persisted, so ordering must remain stable.
enum TaskStatus {
  /// Task is open and counts toward the board and reminders.
  active,

  /// Task has been finished; points have been awarded.
  completed,

  /// Task has been set aside without completion.
  archived;

  static TaskStatus fromIndex(int index) =>
      (index >= 0 && index < TaskStatus.values.length)
          ? TaskStatus.values[index]
          : TaskStatus.active;
}
