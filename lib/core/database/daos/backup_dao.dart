import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/achievement_unlock_table.dart';
import '../tables/health_table.dart';
import '../tables/plan_entry_table.dart';
import '../tables/plan_occurrence_override_table.dart';
import '../tables/plan_series_table.dart';
import '../tables/reminder_table.dart';
import '../tables/reward_table.dart';
import '../tables/subtask_table.dart';
import '../tables/task_table.dart';
import '../tables/tracker_table.dart';
import '../tables/user_stats_table.dart';

part 'backup_dao.g.dart';

/// Every table's rows in one snapshot — the unit of a full backup.
class BackupSnapshot {
  const BackupSnapshot({
    required this.tasks,
    required this.reminders,
    required this.subtasks,
    required this.rewards,
    required this.redemptions,
    required this.userStats,
    this.achievements = const [],
    this.planEntries = const [],
    this.planSeries = const [],
    this.planOverrides = const [],
    this.trackers = const [],
    this.trackerItems = const [],
    this.healthProfile,
    this.meals = const [],
  });

  final List<TaskRow> tasks;
  final List<ReminderRow> reminders;
  final List<SubtaskRow> subtasks;
  final List<RewardRow> rewards;
  final List<RewardRedemptionRow> redemptions;

  /// The singleton stats row (id = 1), or null if it was never created.
  final UserStatsRow? userStats;

  final List<AchievementUnlockRow> achievements;

  final List<PlanEntryRow> planEntries;

  final List<PlanSeriesRow> planSeries;

  final List<PlanOccurrenceOverrideRow> planOverrides;

  final List<TrackerRow> trackers;

  final List<TrackerItemRow> trackerItems;

  /// The singleton BMI profile row (id = 1), or null if never set.
  final HealthProfileRow? healthProfile;

  final List<MealRow> meals;
}

/// Reads and replaces the whole database for export/import (PRD §6.10 — the app
/// is local-first with no cloud sync, so an on-device backup is the only way to
/// move data between devices). Touches every content table, which is why this
/// lives in one dedicated accessor rather than the per-feature DAOs.
///
/// App settings and the secret AI key are intentionally excluded: settings are
/// device preferences and the key lives in secure storage, never in a backup.
@DriftAccessor(
  tables: [
    Tasks,
    Reminders,
    Subtasks,
    Rewards,
    RewardRedemptions,
    UserStats,
    AchievementUnlocks,
    PlanEntries,
    PlanSeries,
    PlanOccurrenceOverrides,
    Trackers,
    TrackerItems,
    HealthProfiles,
    Meals,
  ],
)
class BackupDao extends DatabaseAccessor<AppDatabase> with _$BackupDaoMixin {
  BackupDao(super.db);

  /// Reads every content row into a single snapshot.
  Future<BackupSnapshot> readAll() async {
    return BackupSnapshot(
      tasks: await select(tasks).get(),
      reminders: await select(reminders).get(),
      subtasks: await select(subtasks).get(),
      rewards: await select(rewards).get(),
      redemptions: await select(rewardRedemptions).get(),
      userStats: await (select(userStats)
            ..where((s) => s.id.equals(1)))
          .getSingleOrNull(),
      achievements: await select(achievementUnlocks).get(),
      planEntries: await select(planEntries).get(),
      planSeries: await select(planSeries).get(),
      planOverrides: await select(planOccurrenceOverrides).get(),
      trackers: await select(trackers).get(),
      trackerItems: await select(trackerItems).get(),
      healthProfile: await (select(healthProfiles)
            ..where((p) => p.id.equals(1)))
          .getSingleOrNull(),
      meals: await select(meals).get(),
    );
  }

  /// Atomically replaces all content with [snapshot]: clears the tables, then
  /// inserts the snapshot's rows. Runs in a transaction so a failure leaves the
  /// existing data untouched. Tasks are inserted before reminders to satisfy
  /// the reminder→task foreign key.
  Future<void> replaceAll(BackupSnapshot snapshot) {
    return transaction(() async {
      await delete(trackerItems).go();
      await delete(trackers).go();
      await delete(meals).go();
      await delete(healthProfiles).go();
      await delete(reminders).go();
      await delete(subtasks).go();
      await delete(rewardRedemptions).go();
      await delete(rewards).go();
      await delete(userStats).go();
      await delete(achievementUnlocks).go();
      await delete(planOccurrenceOverrides).go();
      await delete(planSeries).go();
      await delete(planEntries).go();
      await delete(tasks).go();

      await batch((b) {
        b.insertAll(tasks, snapshot.tasks);
        b.insertAll(reminders, snapshot.reminders);
        b.insertAll(subtasks, snapshot.subtasks);
        b.insertAll(rewards, snapshot.rewards);
        b.insertAll(rewardRedemptions, snapshot.redemptions);
        b.insertAll(achievementUnlocks, snapshot.achievements);
        b.insertAll(planEntries, snapshot.planEntries);
        b.insertAll(planSeries, snapshot.planSeries);
        b.insertAll(planOccurrenceOverrides, snapshot.planOverrides);
        b.insertAll(trackers, snapshot.trackers);
        b.insertAll(trackerItems, snapshot.trackerItems);
        b.insertAll(meals, snapshot.meals);
        final stats = snapshot.userStats;
        if (stats != null) b.insert(userStats, stats);
        final health = snapshot.healthProfile;
        if (health != null) b.insert(healthProfiles, health);
      });
    });
  }
}
