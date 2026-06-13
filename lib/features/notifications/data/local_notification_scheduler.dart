import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../tasks/domain/entities/task.dart';
import '../../tasks/domain/entities/task_reminder.dart';
import '../domain/notification_scheduler.dart';

/// `flutter_local_notifications` adapter for [NotificationScheduler]
/// (PRD §6.4 — local, works offline, no server).
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const _reminderChannel = AndroidNotificationDetails(
    'task_reminders',
    'Task Reminders',
    channelDescription: 'Reminders before task deadlines',
    importance: Importance.high,
    priority: Priority.high,
  );

  static const _eventChannel = AndroidNotificationDetails(
    'gamification_events',
    'Points & Penalties',
    channelDescription: 'Penalty and reward notifications',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  NotificationDetails get _reminderDetails =>
      const NotificationDetails(android: _reminderChannel, iOS: DarwinNotificationDetails());

  NotificationDetails get _eventDetails =>
      const NotificationDetails(android: _eventChannel, iOS: DarwinNotificationDetails());

  @override
  Future<void> scheduleReminder(Task task, TaskReminder reminder) async {
    if (reminder.remindAt.isBefore(DateTime.now())) return;
    await _plugin.zonedSchedule(
      reminder.notificationId,
      task.title,
      'Deadline is approaching.',
      tz.TZDateTime.from(reminder.remindAt, tz.local),
      _reminderDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'task:${task.id}',
    );
  }

  @override
  Future<void> cancel(int notificationId) => _plugin.cancel(notificationId);

  @override
  Future<void> cancelForTask(
    String taskId,
    List<TaskReminder> reminders,
  ) async {
    for (final reminder in reminders) {
      await _plugin.cancel(reminder.notificationId);
    }
  }

  @override
  Future<void> showPenaltyNotification(Task task, int penaltyPoints) {
    return _plugin.show(
      _eventId('penalty', task.id),
      'Deadline missed',
      '"${task.title}" was overdue. You lost $penaltyPoints points.',
      _eventDetails,
    );
  }

  @override
  Future<void> showRewardAvailableNotification(int totalPoints) {
    return _plugin.show(
      _eventId('reward', 'available'),
      'Reward unlocked!',
      'You have $totalPoints points — enough to redeem a reward.',
      _eventDetails,
    );
  }

  int _eventId(String kind, String key) =>
      Object.hash(kind, key) & 0x7fffffff;
}
