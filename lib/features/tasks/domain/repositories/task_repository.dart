import '../../../../core/utils/result.dart';
import '../entities/quadrant.dart';
import '../entities/subtask.dart';
import '../entities/task.dart';
import '../entities/task_draft.dart';
import '../entities/task_reminder.dart';
import '../entities/task_status.dart';

/// Contract for task persistence and queries.
///
/// Implemented in the data layer over Drift. Pure CRUD + queries only;
/// cross-feature side effects (awarding points, scheduling notifications) are
/// orchestrated by use cases, not the repository.
abstract interface class TaskRepository {
  /// Streams all tasks, newest first.
  Stream<List<Task>> watchAllTasks();

  /// Streams active tasks within a single [quadrant], ordered by deadline.
  Stream<List<Task>> watchActiveTasksInQuadrant(Quadrant quadrant);

  /// Streams tasks filtered by [status].
  Stream<List<Task>> watchByStatus(TaskStatus status);

  Future<Result<Task>> getTask(String id);

  /// Persists a new task from [draft], assigning id and timestamps.
  Future<Result<Task>> createTask(TaskDraft draft);

  /// Replaces an existing task. Bumps `updatedAt`.
  Future<Result<Task>> updateTask(Task task);

  Future<Result<void>> deleteTask(String id);

  /// Moves a task to another [quadrant] (PRD §6.1 manual move).
  Future<Result<Task>> moveToQuadrant(String id, Quadrant quadrant);

  /// Marks a task completed, stamping [completedAt]. Does NOT award points —
  /// that is the caller's (use case's) responsibility.
  Future<Result<Task>> markCompleted(String id, DateTime completedAt);

  /// Marks the penalty as applied for an overdue task so it never re-applies.
  Future<Result<Task>> markPenaltyApplied(String id);

  /// Returns active tasks whose deadline has passed and whose penalty has not
  /// yet been applied (PRD §6.1 overdue sweep).
  Future<Result<List<Task>>> findNewlyOverdue(DateTime now);

  /// Completed tasks, newest first (PRD §6.9 history).
  Future<Result<List<Task>>> getCompletedHistory();

  /// Prunes completed history beyond the configured cap (PRD §6.9).
  Future<Result<void>> pruneCompletedHistory();

  /// Completed tasks whose `completedAt` falls in [since, until).
  Future<Result<List<Task>>> getCompletedBetween(
    DateTime since,
    DateTime until,
  );

  // ---- Reminders ----

  Future<Result<List<TaskReminder>>> getReminders(String taskId);

  Future<Result<void>> replaceReminders(
    String taskId,
    List<TaskReminder> reminders,
  );

  // ---- Subtasks (checklist) ----

  /// Streams a task's checklist items, ordered by position.
  Stream<List<Subtask>> watchSubtasks(String taskId);

  /// Adds a checklist item to [taskId], appended at the end.
  Future<Result<void>> addSubtask(String taskId, String title);

  /// Replaces a task's whole checklist with [titles] (used by the chatbot).
  Future<Result<void>> replaceSubtasks(String taskId, List<String> titles);

  /// Toggles a checklist item's done state.
  Future<Result<void>> setSubtaskDone(String id, bool done);

  /// Deletes a checklist item.
  Future<Result<void>> deleteSubtask(String id);
}
