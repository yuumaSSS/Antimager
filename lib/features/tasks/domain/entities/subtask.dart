/// A checklist item belonging to a task (PRD §6.1 follow-up).
///
/// Immutable, framework-free value object. Subtasks carry no points; they are a
/// lightweight breakdown of a task to help track progress.
class Subtask {
  const Subtask({
    required this.id,
    required this.taskId,
    required this.title,
    this.done = false,
    this.position = 0,
    required this.createdAt,
  });

  final String id;
  final String taskId;
  final String title;
  final bool done;
  final int position;
  final DateTime createdAt;
}
