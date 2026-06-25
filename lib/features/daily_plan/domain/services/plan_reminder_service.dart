import '../../../../core/constants/app_constants.dart';
import '../../../notifications/domain/notification_scheduler.dart';
import '../entities/plan_entry.dart';

/// Owns the "10 minutes before start" reminder for daily-plan entries — the one
/// place that decides when a plan reminder fires and keeps the OS notification
/// in sync with the entry (schedule on save, cancel on delete/complete).
class PlanReminderService {
  const PlanReminderService(this._scheduler);

  final NotificationScheduler _scheduler;

  /// Stable OS notification id derived from the entry id, so every delivery
  /// path (in-app timer, AlarmManager, background poller) targets the same
  /// notification and the OS de-duplicates it.
  static int notificationIdFor(String entryId) =>
      ('plan:$entryId').hashCode & 0x7fffffff;

  /// Absolute moment the reminder should fire: the entry's start time minus the
  /// lead, or null when the entry has no future reminder.
  static DateTime reminderTimeFor(PlanEntry entry) {
    final start = DateTime(
      entry.date.year,
      entry.date.month,
      entry.date.day,
    ).add(Duration(minutes: entry.startMinute));
    return start.subtract(AppConstants.planReminderLead);
  }

  /// Re-syncs [entry]'s reminder: cancels any existing one, then schedules a
  /// fresh notification if the entry isn't done and its reminder is still in the
  /// future.
  ///
  /// Best-effort: scheduling a reminder is a side effect of a save/edit and must
  /// never throw back into the use case — a notification-plugin failure used to
  /// surface as "something went wrong" on a save that had already committed the
  /// row (so retrying it created duplicates).
  Future<void> sync(PlanEntry entry, {DateTime? now}) async {
    try {
      final id = notificationIdFor(entry.id);
      await _scheduler.cancel(id);
      if (entry.done) return;

      final at = now ?? DateTime.now();
      final when = reminderTimeFor(entry);
      if (!when.isAfter(at)) return;

      await _scheduler.scheduleAt(
        notificationId: id,
        when: when,
        title: entry.title,
        body: 'Starts in ${AppConstants.planReminderLead.inMinutes} minutes.',
      );
    } catch (_) {
      // Reminder scheduling is best-effort; the entry is already saved.
    }
  }

  /// Cancels the reminder for [entryId] (e.g. when the entry is deleted).
  ///
  /// Best-effort: a cancel failure must never block the delete that follows it.
  Future<void> cancel(String entryId) async {
    try {
      await _scheduler.cancel(notificationIdFor(entryId));
    } catch (_) {
      // Ignore — the entry will still be deleted by the caller.
    }
  }
}
