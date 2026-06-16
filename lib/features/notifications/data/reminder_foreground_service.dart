import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../core/database/app_database.dart';
import 'notification_action_handler.dart';

/// Background-isolate entry point. Must be a top-level function annotated with
/// `vm:entry-point` so it survives tree-shaking and can be invoked by the
/// foreground service in its own isolate.
@pragma('vm:entry-point')
void startReminderService() {
  FlutterForegroundTask.setTaskHandler(_ReminderTaskHandler());
}

/// Runs a persistent foreground service (PRD §6.4) so task reminders keep
/// firing even when the app is closed or swiped from recents — the only
/// reliable path on OEMs that drop scheduled AlarmManager alarms.
///
/// The service keeps a background isolate alive that polls the database every
/// [_pollSeconds] and fires due reminders with the same immediate `show()` call
/// the (working) overdue notifications use.
class ReminderForegroundService {
  const ReminderForegroundService._();

  static const _pollSeconds = 30;

  /// Configures the service. Call once before [start] (e.g. at bootstrap).
  static void init() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'antimager_service',
        channelName: 'Background reminders',
        channelDescription:
            'Keeps task reminders running while the app is closed.',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(_pollSeconds * 1000),
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
  }

  /// Starts the service if it isn't already running. Best-effort: a failure
  /// (e.g. notifications disabled) must never crash startup.
  static Future<void> start() async {
    try {
      if (await FlutterForegroundTask.isRunningService) return;
      await FlutterForegroundTask.startService(
        serviceId: 256,
        serviceTypes: [ForegroundServiceTypes.dataSync],
        notificationTitle: 'Antimager',
        notificationText: 'Task reminders are active.',
        callback: startReminderService,
      );
    } catch (_) {
      // Foreground service is best-effort; reminders still work while the app
      // is open via the in-app timers.
    }
  }

  static Future<void> stop() => FlutterForegroundTask.stopService();
}

/// Polls the database in the background isolate and fires due reminders.
class _ReminderTaskHandler extends TaskHandler {
  AppDatabase? _db;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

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

  NotificationDetails get _details => const NotificationDetails(
        android: _reminderChannel,
        iOS: DarwinNotificationDetails(),
      );

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      // So the reminder "Mark done" action completes the task even when fired
      // by this background-isolate service while the app is killed.
      onDidReceiveNotificationResponse: onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    _db = AppDatabase();
    // Catch up on anything already due the moment the service starts.
    await _fireDue();
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    _fireDue();
  }

  /// Shows every reminder whose time has passed, then removes it so it fires
  /// exactly once. The notification id matches the in-app/AlarmManager paths,
  /// so the OS de-duplicates if more than one path fires.
  Future<void> _fireDue() async {
    final db = _db;
    if (db == null) return;
    try {
      final due = await db.taskDao.dueReminders(DateTime.now());
      for (final (reminder, task) in due) {
        await _plugin.show(
          reminder.notificationId,
          task.title,
          'Deadline is approaching.',
          _details,
          payload: 'task:${task.id}',
        );
        await db.taskDao.deleteReminderById(reminder.id);
      }
    } catch (_) {
      // Best-effort; never throw out of the service loop.
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    await _db?.close();
    _db = null;
  }
}
