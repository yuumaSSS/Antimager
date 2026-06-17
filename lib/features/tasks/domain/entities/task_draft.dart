import 'quadrant.dart';
import 'recurrence.dart';

/// Input payload for creating a new task (PRD §6.1).
///
/// Separating the draft from the persisted [Task] keeps id/timestamps out of
/// the creation API — they are assigned by the repository.
class TaskDraft {
  const TaskDraft({
    required this.title,
    this.description,
    required this.quadrant,
    this.deadline,
    required this.points,
    this.recurrence = Recurrence.none,
    this.reminderTimes = const [],
    this.subtaskTitles = const [],
  });

  final String title;
  final String? description;
  final Quadrant quadrant;
  final DateTime? deadline;
  final int points;
  final Recurrence recurrence;

  /// Optional user-defined reminder times (max enforced by the use case).
  final List<DateTime> reminderTimes;

  /// Optional checklist item titles to create alongside the task.
  final List<String> subtaskTitles;
}
