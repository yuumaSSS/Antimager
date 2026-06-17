import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/reminder_table.dart';
import '../tables/subtask_table.dart';
import '../tables/task_table.dart';

part 'task_dao.g.dart';

/// Data-access object for tasks and their reminders.
@DriftAccessor(tables: [Tasks, Reminders, Subtasks])
class TaskDao extends DatabaseAccessor<AppDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  /// Watches every task ordered by creation time (newest first).
  Stream<List<TaskRow>> watchAllTasks() {
    return (select(tasks)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Watches tasks with the given [status] enum index.
  Stream<List<TaskRow>> watchTasksByStatus(int status) {
    return (select(tasks)
          ..where((t) => t.status.equals(status))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Watches active tasks in a single [quadrant].
  Stream<List<TaskRow>> watchActiveTasksInQuadrant(int quadrant) {
    return (select(tasks)
          ..where((t) => t.quadrant.equals(quadrant) & t.status.equals(0))
          ..orderBy([(t) => OrderingTerm.asc(t.deadline)]))
        .watch();
  }

  Future<TaskRow?> findById(String id) {
    return (select(tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> insertTask(TasksCompanion task) => into(tasks).insert(task);

  Future<bool> updateTask(TaskRow task) => update(tasks).replace(task);

  Future<int> deleteTask(String id) {
    return (delete(tasks)..where((t) => t.id.equals(id))).go();
  }

  /// Returns all active tasks whose deadline has passed but whose penalty has
  /// not yet been applied (PRD §6.1 — used by the overdue sweep).
  Future<List<TaskRow>> findNewlyOverdue(DateTime now) {
    return (select(tasks)
          ..where((t) =>
              t.status.equals(0) &
              t.penaltyApplied.equals(false) &
              t.deadline.isSmallerThanValue(now) &
              t.deadline.isNotNull()))
        .get();
  }

  /// Completed tasks ordered newest-first.
  Future<List<TaskRow>> getCompletedHistory() {
    return (select(tasks)
          ..where((t) => t.status.equals(1))
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
        .get();
  }

  /// Deletes completed tasks beyond the most recent [keep] (PRD §6.9 cap).
  Future<void> pruneCompletedHistory(int keep) async {
    final completed = await getCompletedHistory();
    if (completed.length <= keep) return;
    final toDelete = completed.skip(keep).map((t) => t.id).toList();
    await (delete(tasks)..where((t) => t.id.isIn(toDelete))).go();
  }

  /// Counts completed tasks grouped by the calendar day of [Tasks.completedAt]
  /// within the [since]..[until] window, for the weekly bar chart (PRD §6.8).
  Future<List<TaskRow>> getCompletedBetween(DateTime since, DateTime until) {
    return (select(tasks)
          ..where((t) =>
              t.status.equals(1) &
              t.completedAt.isBiggerOrEqualValue(since) &
              t.completedAt.isSmallerThanValue(until)))
        .get();
  }

  // ---- Reminders ----

  Future<void> insertReminder(RemindersCompanion reminder) =>
      into(reminders).insert(reminder);

  Future<List<ReminderRow>> remindersForTask(String taskId) {
    return (select(reminders)..where((r) => r.taskId.equals(taskId))).get();
  }

  Future<void> deleteRemindersForTask(String taskId) {
    return (delete(reminders)..where((r) => r.taskId.equals(taskId))).go();
  }

  /// Reminders whose time has arrived (`remindAt <= now`), paired with their
  /// still-active task. Used by the reminder foreground service to fire
  /// reminders via `show()` while the app is closed.
  Future<List<(ReminderRow, TaskRow)>> dueReminders(DateTime now) async {
    final query = select(reminders).join([
      innerJoin(tasks, tasks.id.equalsExp(reminders.taskId)),
    ])
      ..where(
        reminders.remindAt.isSmallerOrEqualValue(now) &
            tasks.status.equals(0), // TaskStatus.active
      );
    final rows = await query.get();
    return rows
        .map((row) => (row.readTable(reminders), row.readTable(tasks)))
        .toList();
  }

  Future<void> deleteReminderById(String id) {
    return (delete(reminders)..where((r) => r.id.equals(id))).go();
  }

  // ---- Subtasks ----

  /// Watches a task's subtasks ordered by their manual position.
  Stream<List<SubtaskRow>> watchSubtasks(String taskId) {
    return (select(subtasks)
          ..where((s) => s.taskId.equals(taskId))
          ..orderBy([(s) => OrderingTerm.asc(s.position)]))
        .watch();
  }

  Future<List<SubtaskRow>> subtasksForTask(String taskId) {
    return (select(subtasks)
          ..where((s) => s.taskId.equals(taskId))
          ..orderBy([(s) => OrderingTerm.asc(s.position)]))
        .get();
  }

  Future<void> insertSubtask(SubtasksCompanion subtask) =>
      into(subtasks).insert(subtask);

  Future<void> setSubtaskDone(String id, bool done) {
    return (update(subtasks)..where((s) => s.id.equals(id)))
        .write(SubtasksCompanion(done: Value(done)));
  }

  Future<void> deleteSubtask(String id) {
    return (delete(subtasks)..where((s) => s.id.equals(id))).go();
  }

  Future<void> deleteSubtasksForTask(String taskId) {
    return (delete(subtasks)..where((s) => s.taskId.equals(taskId))).go();
  }
}
