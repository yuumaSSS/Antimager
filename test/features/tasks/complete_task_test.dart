import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/gamification/data/repositories/gamification_repository_impl.dart';
import 'package:antimager/features/gamification/domain/services/streak_calculator.dart';
import 'package:antimager/features/notifications/domain/notification_scheduler.dart';
import 'package:antimager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:antimager/features/tasks/domain/entities/quadrant.dart';
import 'package:antimager/features/tasks/domain/entities/task.dart';
import 'package:antimager/features/tasks/domain/entities/task_draft.dart';
import 'package:antimager/features/tasks/domain/entities/task_reminder.dart';
import 'package:antimager/features/tasks/domain/entities/task_status.dart';
import 'package:antimager/features/tasks/domain/entities/recurrence.dart';
import 'package:antimager/features/tasks/domain/usecases/complete_task.dart';
import 'package:antimager/features/tasks/domain/usecases/create_task.dart';
import 'package:antimager/features/tasks/domain/usecases/process_overdue_tasks.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// No-op scheduler that records nothing — notifications are out of scope for
/// these business-logic tests.
class _NoopScheduler implements NotificationScheduler {
  @override
  Future<void> cancel(int notificationId) async {}
  @override
  Future<void> cancelForTask(String taskId, List<TaskReminder> reminders) async {}
  @override
  Future<void> scheduleReminder(Task task, TaskReminder reminder) async {}
  @override
  Future<void> scheduleAt({
    required int notificationId,
    required DateTime when,
    required String title,
    required String body,
  }) async {}
  @override
  Future<void> showPenaltyNotification(Task task, int penaltyPoints) async {}
  @override
  Future<void> showRewardAvailableNotification(int totalPoints) async {}
}

void main() {
  late AppDatabase db;
  late TaskRepositoryImpl tasks;
  late GamificationRepositoryImpl gamification;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tasks = TaskRepositoryImpl(db.taskDao);
    gamification = GamificationRepositoryImpl(db.userStatsDao);
  });

  tearDown(() => db.close());

  test('completing a task awards its points and advances the streak', () async {
    final created = await tasks.createTask(
      const TaskDraft(
        title: 'Write report',
        quadrant: Quadrant.doFirst,
        points: 7,
      ),
    );
    final taskId = created.valueOrNull!.id;

    final completeTask = CompleteTask(
      taskRepository: tasks,
      gamificationRepository: gamification,
      streakCalculator: const StreakCalculator(),
      notifications: _NoopScheduler(),
      createTask: CreateTask(
        taskRepository: tasks,
        notifications: _NoopScheduler(),
      ),
    );

    final result = await completeTask(taskId, now: DateTime(2026, 6, 13, 10));
    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull!.status, TaskStatus.completed);

    final stats = (await gamification.getStats()).valueOrNull!;
    expect(stats.totalPoints, 7);
    expect(stats.currentStreak, 1);
  });

  test('completing a recurring task spawns the next occurrence', () async {
    final created = await tasks.createTask(
      TaskDraft(
        title: 'Daily standup',
        quadrant: Quadrant.schedule,
        points: 3,
        deadline: DateTime(2026, 6, 13, 9),
        recurrence: Recurrence.daily,
      ),
    );
    final taskId = created.valueOrNull!.id;

    final completeTask = CompleteTask(
      taskRepository: tasks,
      gamificationRepository: gamification,
      streakCalculator: const StreakCalculator(),
      notifications: _NoopScheduler(),
      createTask: CreateTask(
        taskRepository: tasks,
        notifications: _NoopScheduler(),
      ),
    );
    await completeTask(taskId, now: DateTime(2026, 6, 13, 8));

    final active = await tasks.watchByStatus(TaskStatus.active).first;
    expect(active.length, 1);
    expect(active.single.title, 'Daily standup');
    expect(active.single.recurrence, Recurrence.daily);
    // Deadline shifted forward by one day.
    expect(active.single.deadline, DateTime(2026, 6, 14, 9));
  });

  test('overdue task is penalised once and points floor at zero', () async {
    // Task worth 4 → penalty of 2, but only 0 points banked → floors at 0.
    await tasks.createTask(
      TaskDraft(
        title: 'Late task',
        quadrant: Quadrant.schedule,
        points: 4,
        deadline: DateTime(2026, 6, 13, 8),
      ),
    );

    final process = ProcessOverdueTasks(
      taskRepository: tasks,
      gamificationRepository: gamification,
      notifications: _NoopScheduler(),
    );

    final after = DateTime(2026, 6, 13, 9);
    final firstRun = await process(now: after);
    expect(firstRun.valueOrNull!.length, 1);
    expect((await gamification.getStats()).valueOrNull!.totalPoints, 0);

    // Re-running must not penalise again (penalty applies exactly once).
    final secondRun = await process(now: after);
    expect(secondRun.valueOrNull!, isEmpty);
  });

  test('penalty deducts from an existing balance', () async {
    await gamification.addPoints(10);

    final created = await tasks.createTask(
      TaskDraft(
        title: 'Worth 6',
        quadrant: Quadrant.doFirst,
        points: 6,
        deadline: DateTime(2026, 6, 13, 8),
      ),
    );

    final process = ProcessOverdueTasks(
      taskRepository: tasks,
      gamificationRepository: gamification,
      notifications: _NoopScheduler(),
    );
    await process(now: DateTime(2026, 6, 13, 9));

    // 10 - (6 ~/ 2) = 7
    expect((await gamification.getStats()).valueOrNull!.totalPoints, 7);
    expect(created.valueOrNull, isNotNull);
  });
}
