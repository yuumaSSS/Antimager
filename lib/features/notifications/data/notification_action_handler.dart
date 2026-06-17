import 'package:drift/drift.dart' show Value;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../gamification/data/repositories/gamification_repository_impl.dart';
import '../../gamification/domain/services/streak_calculator.dart';
import '../../tasks/data/mappers/task_mapper.dart';
import '../../tasks/data/repositories/task_repository_impl.dart';
import '../../tasks/domain/entities/task.dart';
import '../../tasks/domain/entities/task_reminder.dart';
import '../../tasks/domain/entities/task_status.dart';
import '../../tasks/domain/usecases/complete_task.dart';
import '../../tasks/domain/usecases/create_task.dart';
import '../domain/notification_scheduler.dart';
import 'local_notification_scheduler.dart';

/// Action id for the "Mark done" button on reminder notifications (PRD §6.4
/// follow-up). Must match the [AndroidNotificationAction.id] used when posting.
const String completeTaskActionId = 'complete_task';

/// Action id for the "Snooze 1h" button on reminder notifications.
const String snoozeTaskActionId = 'snooze_task';

/// Payload prefix carrying the owning task id, e.g. `task:<uuid>`.
const String _taskPayloadPrefix = 'task:';

/// Foreground notification-response callback. Runs on the main isolate when the
/// app is alive. Routed to the same handler as the background path.
void onNotificationResponse(NotificationResponse response) {
  handleNotificationAction(response);
}

/// Background notification-response callback. Runs in a detached isolate when
/// the app is killed, so it must be a top-level/static entry point and open its
/// own database (mirrors the reminder foreground service).
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  handleNotificationAction(response);
}

/// Handles a reminder action ("Mark done" / "Snooze 1h") from [response]. Safe
/// to call from either isolate; opens and closes its own database.
Future<void> handleNotificationAction(NotificationResponse response) async {
  final action = response.actionId;
  if (action != completeTaskActionId && action != snoozeTaskActionId) return;
  final payload = response.payload;
  if (payload == null || !payload.startsWith(_taskPayloadPrefix)) return;
  final taskId = payload.substring(_taskPayloadPrefix.length);
  if (taskId.isEmpty) return;

  final db = AppDatabase();
  try {
    if (action == completeTaskActionId) {
      await _completeTask(db, taskId);
    } else {
      await _snoozeTask(db, taskId);
    }
  } catch (_) {
    // Best-effort: a failure here must never crash the isolate.
  } finally {
    // Dismiss the notification regardless of outcome.
    final id = response.id;
    if (id != null) {
      try {
        await FlutterLocalNotificationsPlugin().cancel(id);
      } catch (_) {}
    }
    await db.close();
  }
}

/// Completes [taskId] with all its side effects, reusing the domain use case.
Future<void> _completeTask(AppDatabase db, String taskId) async {
  final tasks = TaskRepositoryImpl(db.taskDao);
  final gamification = GamificationRepositoryImpl(db.userStatsDao);
  const noop = _NoopScheduler();
  final complete = CompleteTask(
    taskRepository: tasks,
    gamificationRepository: gamification,
    streakCalculator: const StreakCalculator(),
    notifications: noop,
    createTask: CreateTask(taskRepository: tasks, notifications: noop),
  );
  await complete(taskId);
}

/// Re-schedules a reminder for [taskId] [AppConstants.reminderSnooze] from now,
/// persisting a reminder row (so the foreground service / re-arm picks it up)
/// and scheduling the OS notification as a backstop.
Future<void> _snoozeTask(AppDatabase db, String taskId) async {
  final row = await db.taskDao.findById(taskId);
  if (row == null || TaskStatus.fromIndex(row.status) != TaskStatus.active) {
    return;
  }
  final task = row.toDomain();
  final remindAt = DateTime.now().add(AppConstants.reminderSnooze);
  final notificationId =
      (taskId.hashCode ^ remindAt.millisecondsSinceEpoch) & 0x7fffffff;
  final reminder = TaskReminder(
    id: const Uuid().v4(),
    taskId: taskId,
    remindAt: remindAt,
    notificationId: notificationId,
    isDefault: false,
  );

  // Persist the row — the reliable path that survives process death.
  await db.taskDao.insertReminder(
    RemindersCompanion.insert(
      id: reminder.id,
      taskId: reminder.taskId,
      remindAt: reminder.remindAt,
      notificationId: reminder.notificationId,
      isDefault: const Value(false),
    ),
  );

  // OS-level schedule as a backstop (best-effort; needs an initialised plugin).
  try {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await LocalNotificationScheduler(plugin).scheduleReminder(task, reminder);
  } catch (_) {}
}

/// No-op scheduler for the detached completion path — reminders are re-armed on
/// the next app start, so the action handler need not touch the OS scheduler.
class _NoopScheduler implements NotificationScheduler {
  const _NoopScheduler();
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
