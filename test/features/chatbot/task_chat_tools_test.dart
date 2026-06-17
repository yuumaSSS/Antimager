import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/chatbot/domain/task_chat_tools.dart';
import 'package:antimager/features/gamification/data/repositories/gamification_repository_impl.dart';
import 'package:antimager/features/gamification/domain/services/streak_calculator.dart';
import 'package:antimager/features/notifications/domain/notification_scheduler.dart';
import 'package:antimager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:antimager/features/tasks/domain/entities/quadrant.dart';
import 'package:antimager/features/tasks/domain/entities/recurrence.dart';
import 'package:antimager/features/tasks/domain/entities/subtask.dart';
import 'package:antimager/features/tasks/domain/entities/task.dart';
import 'package:antimager/features/tasks/domain/entities/task_reminder.dart';
import 'package:antimager/features/tasks/domain/entities/task_status.dart';
import 'package:antimager/features/tasks/domain/repositories/task_repository.dart';
import 'package:antimager/features/tasks/domain/usecases/complete_task.dart';
import 'package:antimager/features/tasks/domain/usecases/create_task.dart';
import 'package:antimager/features/tasks/domain/usecases/update_task.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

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
  late TaskRepository tasks;
  late GamificationRepositoryImpl gamification;
  late TaskChatTools tools;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tasks = TaskRepositoryImpl(db.taskDao);
    gamification = GamificationRepositoryImpl(db.userStatsDao);
    final createTask = CreateTask(
      taskRepository: tasks,
      notifications: _NoopScheduler(),
    );
    tools = TaskChatTools(
      createTask: createTask,
      updateTask: UpdateTask(
        taskRepository: tasks,
        notifications: _NoopScheduler(),
      ),
      completeTask: CompleteTask(
        taskRepository: tasks,
        gamificationRepository: gamification,
        streakCalculator: const StreakCalculator(),
        notifications: _NoopScheduler(),
        createTask: createTask,
      ),
      taskRepository: tasks,
    );
  });

  tearDown(() => db.close());

  Future<List<Task>> activeTasks() =>
      tasks.watchByStatus(TaskStatus.active).first;

  test('create_task adds a task to the chosen quadrant', () async {
    final msg = await tools.execute('create_task', {
      'title': 'Buy milk',
      'quadrant': 'do_first',
      'points': 5,
    });
    expect(msg, contains('Created task'));

    final list = await activeTasks();
    expect(list.length, 1);
    expect(list.single.title, 'Buy milk');
    expect(list.single.quadrant, Quadrant.doFirst);
    expect(list.single.points, 5);
  });

  test('create_task rejects invalid points and bad quadrant', () async {
    final badPoints = await tools.execute('create_task', {
      'title': 'X',
      'quadrant': 'do_first',
      'points': 99,
    });
    expect(badPoints, contains('points'));

    final badQuadrant = await tools.execute('create_task', {
      'title': 'X',
      'quadrant': 'nonsense',
      'points': 3,
    });
    expect(badQuadrant, contains('quadrant'));

    expect(await activeTasks(), isEmpty);
  });

  test('update_task edits only the provided fields', () async {
    await tools.execute('create_task', {
      'title': 'Draft report',
      'quadrant': 'schedule',
      'points': 4,
    });
    final id = (await activeTasks()).single.id;

    final msg = await tools.execute('update_task', {
      'id': id,
      'title': 'Draft Q2 report',
      'points': 8,
    });
    expect(msg, contains('Updated task'));

    final updated = (await activeTasks()).single;
    expect(updated.title, 'Draft Q2 report');
    expect(updated.points, 8);
    expect(updated.quadrant, Quadrant.schedule); // unchanged
  });

  test('update_task reports a missing id', () async {
    final msg = await tools.execute('update_task', {
      'id': 'does-not-exist',
      'title': 'x',
    });
    expect(msg, contains('No task found'));
  });

  test('delete_task removes the task', () async {
    await tools.execute('create_task', {
      'title': 'Temp',
      'quadrant': 'eliminate',
      'points': 1,
    });
    final id = (await activeTasks()).single.id;

    final msg = await tools.execute('delete_task', {'id': id});
    expect(msg, contains('Deleted task'));
    expect(await activeTasks(), isEmpty);
  });

  test('complete_task marks done, awards points and advances the streak',
      () async {
    await tools.execute('create_task', {
      'title': 'Ship release',
      'quadrant': 'do_first',
      'points': 6,
    });
    final id = (await activeTasks()).single.id;

    final msg = await tools.execute('complete_task', {'id': id});
    expect(msg, contains('Completed task'));

    // No longer active; awarded its points; streak advanced.
    expect(await activeTasks(), isEmpty);
    final stats = (await gamification.getStats()).valueOrNull!;
    expect(stats.totalPoints, 6);
    expect(stats.currentStreak, 1);
  });

  test('complete_task reports a missing id', () async {
    final msg = await tools.execute('complete_task', {'id': 'nope'});
    expect(msg, contains('Could not complete'));
  });

  test('set_subtask checks off and re-opens a checklist item', () async {
    await tools.execute('create_task', {
      'title': 'Groceries',
      'quadrant': 'do_first',
      'points': 2,
      'subtasks': ['Milk', 'Eggs'],
    });
    final taskId = (await activeTasks()).single.id;
    final items = await tasks.watchSubtasks(taskId).first;
    final milkId = items.firstWhere((s) => s.title == 'Milk').id;

    final msg = await tools.execute('set_subtask', {'id': milkId});
    expect(msg, contains('Checked off'));
    expect(
      (await tasks.watchSubtasks(taskId).first)
          .firstWhere((s) => s.id == milkId)
          .done,
      isTrue,
    );

    await tools.execute('set_subtask', {'id': milkId, 'done': false});
    expect(
      (await tasks.watchSubtasks(taskId).first)
          .firstWhere((s) => s.id == milkId)
          .done,
      isFalse,
    );
  });

  Future<List<DateTime>> customReminderTimes(String taskId) async {
    final reminders = (await tasks.getReminders(taskId)).valueOrNull ?? const [];
    return reminders.where((r) => !r.isDefault).map((r) => r.remindAt).toList();
  }

  // Reminders persist at second precision, so build test times without
  // sub-second components to keep round-trip comparisons exact.
  DateTime atSecond(Duration fromNow) {
    final t = DateTime.now().add(fromNow);
    return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
  }

  test('create_task stores the default plus custom reminders', () async {
    final deadline = atSecond(const Duration(days: 10));
    final custom = deadline.subtract(const Duration(days: 1));

    await tools.execute('create_task', {
      'title': 'Ship it',
      'quadrant': 'do_first',
      'points': 5,
      'deadline': deadline.toIso8601String(),
      'reminders': [custom.toIso8601String()],
    });
    final id = (await activeTasks()).single.id;

    final all = (await tasks.getReminders(id)).valueOrNull ?? const [];
    expect(all.where((r) => r.isDefault), hasLength(1)); // automatic 1h-before
    expect(await customReminderTimes(id), [custom]);
  });

  test('update_task replaces custom reminders and clears with []', () async {
    final deadline = atSecond(const Duration(days: 10));
    await tools.execute('create_task', {
      'title': 'Plan',
      'quadrant': 'schedule',
      'points': 3,
      'deadline': deadline.toIso8601String(),
      'reminders': [deadline.subtract(const Duration(days: 2)).toIso8601String()],
    });
    final id = (await activeTasks()).single.id;

    final replacement = deadline.subtract(const Duration(days: 3));
    await tools.execute('update_task', {
      'id': id,
      'reminders': [replacement.toIso8601String()],
    });
    expect(await customReminderTimes(id), [replacement]);

    // Omitting reminders preserves them.
    await tools.execute('update_task', {'id': id, 'points': 7});
    expect(await customReminderTimes(id), [replacement]);

    // Empty array clears them.
    await tools.execute('update_task', {'id': id, 'reminders': <String>[]});
    expect(await customReminderTimes(id), isEmpty);
  });

  test('create_task sets recurrence and an initial checklist', () async {
    await tools.execute('create_task', {
      'title': 'Daily review',
      'quadrant': 'schedule',
      'points': 3,
      'recurrence': 'daily',
      'subtasks': ['Inbox zero', 'Plan tomorrow'],
    });
    final task = (await activeTasks()).single;
    expect(task.recurrence, Recurrence.daily);

    final items = await tasks.watchSubtasks(task.id).first;
    expect(items.map((s) => s.title), ['Inbox zero', 'Plan tomorrow']);
  });

  test('create_task rejects an invalid recurrence', () async {
    final msg = await tools.execute('create_task', {
      'title': 'X',
      'quadrant': 'do_first',
      'points': 2,
      'recurrence': 'fortnightly',
    });
    expect(msg, contains('recurrence must be one of'));
    expect(await activeTasks(), isEmpty);
  });

  test('update_task changes recurrence and replaces the checklist', () async {
    await tools.execute('create_task', {
      'title': 'Task',
      'quadrant': 'do_first',
      'points': 4,
      'subtasks': ['old'],
    });
    final id = (await activeTasks()).single.id;

    await tools.execute('update_task', {
      'id': id,
      'recurrence': 'weekly',
      'subtasks': ['new a', 'new b'],
    });

    final task = (await activeTasks()).single;
    expect(task.recurrence, Recurrence.weekly);
    final items = await tasks.watchSubtasks(id).first;
    expect(items.map((Subtask s) => s.title), ['new a', 'new b']);

    // Empty array clears the checklist.
    await tools.execute('update_task', {'id': id, 'subtasks': <String>[]});
    expect(await tasks.watchSubtasks(id).first, isEmpty);
  });
}
