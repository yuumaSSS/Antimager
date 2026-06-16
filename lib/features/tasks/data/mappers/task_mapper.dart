import '../../../../core/database/app_database.dart';
import '../../domain/entities/quadrant.dart';
import '../../domain/entities/recurrence.dart';
import '../../domain/entities/subtask.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_reminder.dart';
import '../../domain/entities/task_status.dart';

/// Translates between Drift rows and domain entities for the tasks feature.
///
/// Keeping mapping in one place isolates the domain from Drift's generated
/// types — entities never import the database.
extension TaskRowMapper on TaskRow {
  Task toDomain() => Task(
        id: id,
        title: title,
        description: description,
        quadrant: Quadrant.fromIndex(quadrant),
        deadline: deadline,
        points: points,
        status: TaskStatus.fromIndex(status),
        recurrence: Recurrence.fromIndex(recurrence),
        penaltyApplied: penaltyApplied,
        createdAt: createdAt,
        updatedAt: updatedAt,
        completedAt: completedAt,
      );
}

extension TaskDomainMapper on Task {
  TaskRow toRow() => TaskRow(
        id: id,
        title: title,
        description: description,
        quadrant: quadrant.index,
        deadline: deadline,
        points: points,
        status: status.index,
        recurrence: recurrence.index,
        penaltyApplied: penaltyApplied,
        createdAt: createdAt,
        updatedAt: updatedAt,
        completedAt: completedAt,
      );
}

extension ReminderRowMapper on ReminderRow {
  TaskReminder toDomain() => TaskReminder(
        id: id,
        taskId: taskId,
        remindAt: remindAt,
        notificationId: notificationId,
        isDefault: isDefault,
      );
}

extension SubtaskRowMapper on SubtaskRow {
  Subtask toDomain() => Subtask(
        id: id,
        taskId: taskId,
        title: title,
        done: done,
        position: position,
        createdAt: createdAt,
      );
}
