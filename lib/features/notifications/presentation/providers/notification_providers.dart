import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local_notification_scheduler.dart';
import '../../domain/notification_scheduler.dart';

/// The configured `flutter_local_notifications` plugin instance.
///
/// Override this in `main()` with an instance that has already been
/// initialised (channels, timezone, permissions) — see
/// `NotificationBootstrap.ensureInitialized`.
final notificationPluginProvider =
    Provider<FlutterLocalNotificationsPlugin>((ref) {
  return FlutterLocalNotificationsPlugin();
});

/// The app-wide notification scheduler used by use cases.
final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  return LocalNotificationScheduler(ref.watch(notificationPluginProvider));
});
