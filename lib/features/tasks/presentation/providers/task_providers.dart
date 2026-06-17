import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/quadrant.dart';
import '../../domain/entities/subtask.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_status.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/complete_task.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/process_overdue_tasks.dart';
import '../../domain/usecases/rearm_reminders.dart';
import '../../domain/usecases/update_task.dart';

/// The task repository, wired to the shared database.
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return TaskRepositoryImpl(db.taskDao);
});

// ---- Use cases ----

final createTaskProvider = Provider<CreateTask>((ref) {
  return CreateTask(
    taskRepository: ref.watch(taskRepositoryProvider),
    notifications: ref.watch(notificationSchedulerProvider),
  );
});

final updateTaskProvider = Provider<UpdateTask>((ref) {
  return UpdateTask(
    taskRepository: ref.watch(taskRepositoryProvider),
    notifications: ref.watch(notificationSchedulerProvider),
  );
});

final completeTaskProvider = Provider<CompleteTask>((ref) {
  return CompleteTask(
    taskRepository: ref.watch(taskRepositoryProvider),
    gamificationRepository: ref.watch(gamificationRepositoryProvider),
    streakCalculator: ref.watch(streakCalculatorProvider),
    notifications: ref.watch(notificationSchedulerProvider),
    createTask: ref.watch(createTaskProvider),
  );
});

final processOverdueTasksProvider = Provider<ProcessOverdueTasks>((ref) {
  return ProcessOverdueTasks(
    taskRepository: ref.watch(taskRepositoryProvider),
    gamificationRepository: ref.watch(gamificationRepositoryProvider),
    notifications: ref.watch(notificationSchedulerProvider),
  );
});

final rearmRemindersProvider = Provider<RearmReminders>((ref) {
  return RearmReminders(
    taskRepository: ref.watch(taskRepositoryProvider),
    notifications: ref.watch(notificationSchedulerProvider),
  );
});

// ---- Reactive queries ----

/// All tasks, newest first.
final allTasksProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(taskRepositoryProvider).watchAllTasks();
});

/// Active tasks within a single quadrant (family keyed by [Quadrant]).
final tasksInQuadrantProvider =
    StreamProvider.family<List<Task>, Quadrant>((ref, quadrant) {
  return ref.watch(taskRepositoryProvider).watchActiveTasksInQuadrant(quadrant);
});

/// Tasks filtered by status (family keyed by [TaskStatus]).
final tasksByStatusProvider =
    StreamProvider.family<List<Task>, TaskStatus>((ref, status) {
  return ref.watch(taskRepositoryProvider).watchByStatus(status);
});

/// A task's checklist items (family keyed by task id).
final subtasksProvider =
    StreamProvider.family<List<Subtask>, String>((ref, taskId) {
  return ref.watch(taskRepositoryProvider).watchSubtasks(taskId);
});

/// Count of active tasks per quadrant, for the board badges.
final quadrantCountsProvider = Provider<Map<Quadrant, int>>((ref) {
  final tasks = ref.watch(allTasksProvider).valueOrNull ?? const [];
  final counts = {for (final q in Quadrant.values) q: 0};
  for (final task in tasks) {
    if (task.status == TaskStatus.active) {
      counts[task.quadrant] = (counts[task.quadrant] ?? 0) + 1;
    }
  }
  return counts;
});
