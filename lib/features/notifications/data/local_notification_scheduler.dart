import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../tasks/domain/entities/task.dart';
import '../../tasks/domain/entities/task_reminder.dart';
import '../domain/notification_scheduler.dart';
import 'notification_action_handler.dart';

/// `flutter_local_notifications` adapter for [NotificationScheduler]
/// (PRD §6.4 — local, works offline, no server).
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  /// In-app timers that fire each reminder via the same immediate `show()` path
  /// as overdue notifications (see [scheduleReminder]). Keyed by notification id
  /// so they can be replaced/cancelled. Lost on process death — re-armed on app
  /// start (`RearmReminders`) and backed by `zonedSchedule` for the killed case.
  final Map<int, Timer> _timers = {};

  static const _reminderChannel = AndroidNotificationDetails(
    'task_reminders',
    'Task Reminders',
    channelDescription: 'Reminders before task deadlines',
    importance: Importance.high,
    priority: Priority.high,
    actions: [
      AndroidNotificationAction(
        completeTaskActionId,
        'Mark done',
        showsUserInterface: false,
        cancelNotification: true,
      ),
      AndroidNotificationAction(
        snoozeTaskActionId,
        'Snooze 1h',
        showsUserInterface: false,
        cancelNotification: true,
      ),
    ],
  );

  static const _eventChannel = AndroidNotificationDetails(
    'gamification_events',
    'Points & Penalties',
    channelDescription: 'Penalty and reward notifications',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  // Daily-plan reminders — no task "Mark done"/"Snooze" actions apply here.
  static const _planChannel = AndroidNotificationDetails(
    'plan_reminders',
    'Daily Plan Reminders',
    channelDescription: 'Reminders before a planned time block starts',
    importance: Importance.high,
    priority: Priority.high,
  );

  NotificationDetails get _reminderDetails =>
      const NotificationDetails(android: _reminderChannel, iOS: DarwinNotificationDetails());

  NotificationDetails get _eventDetails =>
      const NotificationDetails(android: _eventChannel, iOS: DarwinNotificationDetails());

  NotificationDetails get _planDetails =>
      const NotificationDetails(android: _planChannel, iOS: DarwinNotificationDetails());

  @override
  Future<void> scheduleReminder(Task task, TaskReminder reminder) async {
    final now = DateTime.now();
    if (reminder.remindAt.isBefore(now)) return;

    // (1) In-app timer that mirrors the overdue path exactly: when the reminder
    // time arrives, call `_plugin.show()` — the same immediate notification that
    // works for overdue tasks. This is the reliable path while the app process
    // is alive, including on OEMs that silently drop AlarmManager alarms.
    _timers.remove(reminder.notificationId)?.cancel();
    _timers[reminder.notificationId] = Timer(
      reminder.remindAt.difference(now),
      () {
        _timers.remove(reminder.notificationId);
        _showReminderNow(task, reminder);
      },
    );

    // (2) AlarmManager schedule as a backstop for when the app is killed (works
    // on devices that honour it). Fired unawaited: on some OEMs `zonedSchedule`
    // blocks for seconds, and awaiting it per-reminder used to stall the Save
    // button (and app startup, which re-arms every reminder). The in-app timer
    // above is the reliable live path, so the backstop need not block the caller.
    unawaited(_scheduleReminderBackstop(task, reminder));
  }

  /// AlarmManager backstop for [scheduleReminder]: exact first (precise), then
  /// inexact if exact alarms are denied. Guarded + time-bounded so it never
  /// throws or hangs.
  Future<void> _scheduleReminderBackstop(
    Task task,
    TaskReminder reminder,
  ) async {
    final when = tz.TZDateTime.from(reminder.remindAt, tz.local);
    if (await _tryZonedSchedule(
      task,
      reminder,
      when,
      AndroidScheduleMode.exactAllowWhileIdle,
    )) {
      return;
    }
    await _tryZonedSchedule(
      task,
      reminder,
      when,
      AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// Shows a reminder immediately via the same `show()` call as the (working)
  /// overdue notifications. Fired by the in-app timer in [scheduleReminder].
  Future<void> _showReminderNow(Task task, TaskReminder reminder) async {
    try {
      await _plugin.show(
        reminder.notificationId,
        task.title,
        'Deadline is approaching.',
        _reminderDetails,
        payload: 'task:${task.id}',
      );
    } catch (_) {
      // Best-effort; never throw out of a timer callback.
    }
  }

  /// Schedules one reminder in [mode], returning whether it succeeded. Never
  /// throws (errors → false) and never hangs longer than a few seconds.
  Future<bool> _tryZonedSchedule(
    Task task,
    TaskReminder reminder,
    tz.TZDateTime when,
    AndroidScheduleMode mode,
  ) async {
    try {
      await _plugin
          .zonedSchedule(
            reminder.notificationId,
            task.title,
            'Deadline is approaching.',
            when,
            _reminderDetails,
            androidScheduleMode: mode,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            payload: 'task:${task.id}',
          )
          .timeout(const Duration(seconds: 5));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> scheduleAt({
    required int notificationId,
    required DateTime when,
    required String title,
    required String body,
  }) async {
    final now = DateTime.now();
    if (when.isBefore(now)) return;

    // (1) In-app timer — the reliable path while the process is alive.
    _timers.remove(notificationId)?.cancel();
    _timers[notificationId] = Timer(when.difference(now), () {
      _timers.remove(notificationId);
      _plugin.show(notificationId, title, body, _planDetails).catchError((_) {});
    });

    // (2) AlarmManager backstop for when the app is killed. Fired unawaited so a
    // slow/hanging `zonedSchedule` on some OEMs never blocks the caller: saving a
    // recurring plan materialises many reminders and app startup re-arms them all
    // sequentially, so awaiting each here used to stall the Save button and wedge
    // the app behind the splash screen.
    unawaited(_scheduleAtBackstop(notificationId, when, title, body));
  }

  /// AlarmManager backstop for [scheduleAt]: exact first, falling back to
  /// inexact. Guarded + time-bounded so it never throws or hangs.
  Future<void> _scheduleAtBackstop(
    int notificationId,
    DateTime when,
    String title,
    String body,
  ) async {
    final tzWhen = tz.TZDateTime.from(when, tz.local);
    for (final mode in const [
      AndroidScheduleMode.exactAllowWhileIdle,
      AndroidScheduleMode.inexactAllowWhileIdle,
    ]) {
      try {
        await _plugin
            .zonedSchedule(
              notificationId,
              title,
              body,
              tzWhen,
              _planDetails,
              androidScheduleMode: mode,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
            )
            .timeout(const Duration(seconds: 5));
        return;
      } catch (_) {
        // Try the next (less strict) mode.
      }
    }
  }

  @override
  Future<void> cancel(int notificationId) {
    _timers.remove(notificationId)?.cancel();
    return _plugin.cancel(notificationId);
  }

  @override
  Future<void> cancelForTask(
    String taskId,
    List<TaskReminder> reminders,
  ) async {
    for (final reminder in reminders) {
      _timers.remove(reminder.notificationId)?.cancel();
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
