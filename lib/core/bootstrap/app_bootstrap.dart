import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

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
    tz_data.initializeTimeZones();
    await _configureLocalTimezone();

    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _requestNotificationPermissions(plugin);
    await _warmUpSecureStorage();

    return [
      notificationPluginProvider.overrideWithValue(plugin),
    ];
  }

  /// Points the `timezone` package at the device's actual local zone, so
  /// reminders scheduled at a wall-clock time fire at that local time.
  ///
  /// Without this, `tz.local` stays UTC and `zonedSchedule` is off by the
  /// device's UTC offset (e.g. reminders fire 7 hours late in WIB/UTC+7).
  static Future<void> _configureLocalTimezone() async {
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (_) {
      // Best-effort: if the platform can't report a zone, leave the default
      // (UTC) rather than crash startup.
    }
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
  /// the app was closed when a deadline passed (PRD §6.1).
  static Future<void> onAppStart(ProviderContainer container) async {
    await container.read(processOverdueTasksProvider)();
  }
}
