import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/task_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/quadrant.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_draft.dart';
import '../../domain/entities/task_reminder.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/repositories/task_repository.dart';
import '../mappers/task_mapper.dart';

/// Drift-backed implementation of [TaskRepository].
class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._dao, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final TaskDao _dao;
  final Uuid _uuid;

  @override
  Stream<List<Task>> watchAllTasks() {
    return _dao.watchAllTasks().map(
          (rows) => rows.map((r) => r.toDomain()).toList(),
        );
  }

  @override
  Stream<List<Task>> watchActiveTasksInQuadrant(Quadrant quadrant) {
    return _dao.watchActiveTasksInQuadrant(quadrant.index).map(
          (rows) => rows.map((r) => r.toDomain()).toList(),
        );
  }

  @override
  Stream<List<Task>> watchByStatus(TaskStatus status) {
    return _dao.watchTasksByStatus(status.index).map(
          (rows) => rows.map((r) => r.toDomain()).toList(),
        );
  }

  @override
  Future<Result<Task>> getTask(String id) async {
    try {
      final row = await _dao.findById(id);
      if (row == null) return const FailureResult(NotFoundFailure());
      return Success(row.toDomain());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Task>> createTask(TaskDraft draft) async {
    if (draft.title.trim().isEmpty) {
      return const FailureResult(ValidationFailure('Title is required.'));
    }
    if (draft.points < AppConstants.minTaskPoints ||
        draft.points > AppConstants.maxTaskPoints) {
      return const FailureResult(
        ValidationFailure('Points must be between 1 and 10.'),
      );
    }

    try {
      final now = DateTime.now();
      final id = _uuid.v4();
      await _dao.insertTask(
        TasksCompanion.insert(
          id: id,
          title: draft.title.trim(),
          description: Value(draft.description),
          quadrant: draft.quadrant.index,
          deadline: Value(draft.deadline),
          points: draft.points,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final row = await _dao.findById(id);
      return Success(row!.toDomain());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Task>> updateTask(Task task) async {
    if (!task.hasValidPoints) {
      return const FailureResult(
        ValidationFailure('Points must be between 1 and 10.'),
      );
    }
    try {
      final updated = task.copyWith(updatedAt: DateTime.now());
      final ok = await _dao.updateTask(updated.toRow());
      if (!ok) return const FailureResult(NotFoundFailure());
      return Success(updated);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteTask(String id) async {
    try {
      // Reminders cascade-delete via the foreign key.
      final count = await _dao.deleteTask(id);
      if (count == 0) return const FailureResult(NotFoundFailure());
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Task>> moveToQuadrant(String id, Quadrant quadrant) async {
    final result = await getTask(id);
    return switch (result) {
      FailureResult(:final failure) => FailureResult(failure),
      Success(:final value) =>
        await updateTask(value.copyWith(quadrant: quadrant)),
    };
  }

  @override
  Future<Result<Task>> markCompleted(String id, DateTime completedAt) async {
    final result = await getTask(id);
    return switch (result) {
      FailureResult(:final failure) => FailureResult(failure),
      Success(:final value) => await updateTask(
          value.copyWith(
            status: TaskStatus.completed,
            completedAt: () => completedAt,
          ),
        ),
    };
  }

  @override
  Future<Result<Task>> markPenaltyApplied(String id) async {
    final result = await getTask(id);
    return switch (result) {
      FailureResult(:final failure) => FailureResult(failure),
      Success(:final value) =>
        await updateTask(value.copyWith(penaltyApplied: true)),
    };
  }

  @override
  Future<Result<List<Task>>> findNewlyOverdue(DateTime now) async {
    try {
      final rows = await _dao.findNewlyOverdue(now);
      return Success(rows.map((r) => r.toDomain()).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<Task>>> getCompletedHistory() async {
    try {
      final rows = await _dao.getCompletedHistory();
      return Success(rows.map((r) => r.toDomain()).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> pruneCompletedHistory() async {
    try {
      await _dao.pruneCompletedHistory(AppConstants.maxCompletedTaskHistory);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<Task>>> getCompletedBetween(
    DateTime since,
    DateTime until,
  ) async {
    try {
      final rows = await _dao.getCompletedBetween(since, until);
      return Success(rows.map((r) => r.toDomain()).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<TaskReminder>>> getReminders(String taskId) async {
    try {
      final rows = await _dao.remindersForTask(taskId);
      return Success(rows.map((r) => r.toDomain()).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> replaceReminders(
    String taskId,
    List<TaskReminder> reminders,
  ) async {
    try {
      await _dao.deleteRemindersForTask(taskId);
      for (final reminder in reminders) {
        await _dao.insertReminder(
          RemindersCompanion.insert(
            id: reminder.id,
            taskId: taskId,
            remindAt: reminder.remindAt,
            notificationId: reminder.notificationId,
            isDefault: Value(reminder.isDefault),
          ),
        );
      }
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}
