import 'package:drift/drift.dart';

import 'task_table.dart';

/// Scheduled reminders for a task (PRD §6.4).
///
/// Up to [AppConstants.maxRemindersPerTask] user-defined reminders plus the
/// default 1-hour-before reminder. [notificationId] maps to the OS-level
/// `flutter_local_notifications` id so reminders can be cancelled when the
/// task is deleted or completed.
@DataClassName('ReminderRow')
class Reminders extends Table {
  TextColumn get id => text()();

  TextColumn get taskId =>
      text().references(Tasks, #id, onDelete: KeyAction.cascade)();

  DateTimeColumn get remindAt => dateTime()();

  /// Stable integer id used for the OS notification.
  IntColumn get notificationId => integer()();

  /// Whether this reminder was created automatically (the default lead-time
  /// reminder) rather than added by the user.
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
