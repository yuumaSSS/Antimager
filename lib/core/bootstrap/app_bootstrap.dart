import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

import '../constants/app_constants.dart';
import '../providers/core_providers.dart';
import '../../features/daily_plan/presentation/providers/daily_plan_providers.dart';
import '../../features/gamification/presentation/providers/gamification_providers.dart';
import '../../features/notifications/data/notification_action_handler.dart';
import '../../features/notifications/data/reminder_foreground_service.dart';
import '../../features/notifications/presentation/providers/notification_providers.dart';
import '../../features/tasks/presentation/providers/task_providers.dart';

/// One-time application bootstrap: initialises timezones and the local
/// notification plugin, and builds the Riverpod overrides the app runs with.
///
/// Call [createOverrides] before constructing the root `ProviderScope`, then
/// run [onAppStart] once the container exists.
class AppBootstrap {
  const AppBootstrap._();

  /// Initialises platform services and returns provider overrides.
  static Future<List<Override>> createOverrides() async {
    // Loads the tz database so `flutter_local_notifications.zonedSchedule` has a
    // valid timezone context. We pass explicit instants via `TZDateTime.from`,
    // which preserves the absolute moment regardless of `tz.local`, so the
    // device's local zone never needs to be resolved here.
    tz_data.initializeTimeZones();

    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      // Foreground + background handlers for the reminder "Mark done" action
      // (PRD §6.4 follow-up). The background handler is a top-level entry point
      // that completes the task from its own isolate when the app is killed.
      onDidReceiveNotificationResponse: onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    await _requestNotificationPermissions(plugin);
    // Configure the reminder foreground service (started in onAppStart) so
    // reminders keep firing when the app is closed (PRD §6.4).
    ReminderForegroundService.init();
    await _warmUpSecureStorage();

    return [
      notificationPluginProvider.overrideWithValue(plugin),
    ];
  }

  /// Forces the (slow, Keystore-backed) secure-storage cipher to initialise
  /// here at launch — behind the native splash, with no user input pending —
  /// instead of on the first real use (e.g. saving the API key). On emulators
  /// the first Keystore key generation can take seconds and blocks the
  /// platform main thread, which otherwise shows up as an ANR when the user
  /// taps Save (PRD §6.6).
  static Future<void> _warmUpSecureStorage() async {
    try {
      const storage = FlutterSecureStorage();
      // A write exercises the encryption path, forcing the one-time Keystore
      // key generation now (the slow part). Subsequent reads/writes are fast.
      await storage.write(key: '__warmup__', value: '1');
      await storage.delete(key: '__warmup__');
    } catch (_) {
      // Warm-up is best-effort; a failure here must never block startup.
    }
  }

  /// Requests the runtime notification permission. On Android 13+ the
  /// `POST_NOTIFICATIONS` permission must be granted or scheduled reminders
  /// silently never appear (PRD §6.4).
  static Future<void> _requestNotificationPermissions(
    FlutterLocalNotificationsPlugin plugin,
  ) async {
    final android = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    // Exact alarms back the `exactAllowWhileIdle` reminders. The app declares
    // USE_EXACT_ALARM (auto-granted), but request defensively so scheduling
    // isn't silently downgraded/dropped on stricter OEM builds (Android 12+).
    await android?.requestExactAlarmsPermission();

    final ios = plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Runs startup side effects: sweeps overdue tasks so penalties land even if
  /// the app was closed when a deadline passed (PRD §6.1), and re-arms reminder
  /// timers (which don't survive process death) so they fire while the app runs.
  static Future<void> onAppStart(ProviderContainer container) async {
    await container.read(processOverdueTasksProvider)();
    // Consume streak freezes for any missed days (or reset a broken streak)
    // before the UI reads the streak.
    await container.read(maintainStreakProvider)();
    await container.read(rearmRemindersProvider)();
    // Materialise recurring plan templates a couple of weeks ahead so their
    // occurrences exist as real rows before we re-arm plan reminders below.
    final now = container.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    await container.read(materializePlanEntriesProvider)(
      today,
      today.add(
        const Duration(days: AppConstants.planMaterializeHorizonDays),
      ),
      now: now,
    );
    await container.read(rearmPlanRemindersProvider)();
    // Start the background service while the app is in the foreground (an FGS
    // can't be started from the background on modern Android).
    await ReminderForegroundService.start();
  }
}
