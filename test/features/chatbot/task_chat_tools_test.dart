import 'package:anti_mager/core/database/app_database.dart';
import 'package:anti_mager/features/chatbot/domain/task_chat_tools.dart';
import 'package:anti_mager/features/notifications/domain/notification_scheduler.dart';
import 'package:anti_mager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:anti_mager/features/tasks/domain/entities/quadrant.dart';
import 'package:anti_mager/features/tasks/domain/entities/task.dart';
import 'package:anti_mager/features/tasks/domain/entities/task_reminder.dart';
import 'package:anti_mager/features/tasks/domain/entities/task_status.dart';
import 'package:anti_mager/features/tasks/domain/repositories/task_repository.dart';
import 'package:anti_mager/features/tasks/domain/usecases/create_task.dart';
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
  Future<void> showPenaltyNotification(Task task, int penaltyPoints) async {}
  @override
  Future<void> showRewardAvailableNotification(int totalPoints) async {}
}

void main() {
  late AppDatabase db;
  late TaskRepository tasks;
  late TaskChatTools tools;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tasks = TaskRepositoryImpl(db.taskDao);
    tools = TaskChatTools(
      createTask: CreateTask(
        taskRepository: tasks,
        notifications: _NoopScheduler(),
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
}
