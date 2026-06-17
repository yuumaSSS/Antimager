import 'package:antimager/features/daily_plan/domain/entities/plan_entry.dart';
import 'package:antimager/features/daily_plan/domain/services/plan_reminder_service.dart';
import 'package:antimager/features/notifications/domain/notification_scheduler.dart';
import 'package:antimager/features/tasks/domain/entities/task.dart';
import 'package:antimager/features/tasks/domain/entities/task_reminder.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what was scheduled/cancelled so we can assert on the side effects.
class _RecordingScheduler implements NotificationScheduler {
  final scheduled = <(int, DateTime, String)>[];
  final cancelled = <int>[];

  @override
  Future<void> scheduleAt({
    required int notificationId,
    required DateTime when,
    required String title,
    required String body,
  }) async {
    scheduled.add((notificationId, when, title));
  }

  @override
  Future<void> cancel(int notificationId) async => cancelled.add(notificationId);

  @override
  Future<void> cancelForTask(String taskId, List<TaskReminder> reminders) async {}
  @override
  Future<void> scheduleReminder(Task task, TaskReminder reminder) async {}
  @override
  Future<void> showPenaltyNotification(Task task, int penaltyPoints) async {}
  @override
  Future<void> showRewardAvailableNotification(int totalPoints) async {}
}

PlanEntry _entry({
  required int startMinute,
  bool done = false,
  DateTime? date,
}) {
  final d = date ?? DateTime(2026, 6, 16);
  return PlanEntry(
    id: 'e1',
    date: d,
    startMinute: startMinute,
    title: 'Deep work',
    done: done,
    createdAt: d,
  );
}

void main() {
  test('reminder time is 10 minutes before the start', () {
    final entry = _entry(startMinute: 9 * 60); // 09:00
    expect(
      PlanReminderService.reminderTimeFor(entry),
      DateTime(2026, 6, 16, 8, 50),
    );
  });

  test('sync schedules a future reminder and cancels first', () async {
    final scheduler = _RecordingScheduler();
    final service = PlanReminderService(scheduler);
    final entry = _entry(startMinute: 9 * 60);

    await service.sync(entry, now: DateTime(2026, 6, 16, 8, 0));

    expect(scheduler.cancelled, isNotEmpty); // always clears the old one
    expect(scheduler.scheduled.length, 1);
    expect(scheduler.scheduled.single.$2, DateTime(2026, 6, 16, 8, 50));
    expect(scheduler.scheduled.single.$3, 'Deep work');
  });

  test('sync does not schedule when the reminder time has passed', () async {
    final scheduler = _RecordingScheduler();
    final service = PlanReminderService(scheduler);
    final entry = _entry(startMinute: 9 * 60);

    await service.sync(entry, now: DateTime(2026, 6, 16, 8, 55));
    expect(scheduler.scheduled, isEmpty);
  });

  test('a done entry only cancels, never schedules', () async {
    final scheduler = _RecordingScheduler();
    final service = PlanReminderService(scheduler);
    final entry = _entry(startMinute: 9 * 60, done: true);

    await service.sync(entry, now: DateTime(2026, 6, 16, 8, 0));
    expect(scheduler.scheduled, isEmpty);
    expect(scheduler.cancelled, isNotEmpty);
  });

  test('notification id is stable for the same entry id', () {
    expect(
      PlanReminderService.notificationIdFor('e1'),
      PlanReminderService.notificationIdFor('e1'),
    );
  });
}
