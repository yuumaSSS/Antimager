// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_dao.dart';

// ignore_for_file: type=lint
mixin _$BackupDaoMixin on DatabaseAccessor<AppDatabase> {
  $TasksTable get tasks => attachedDatabase.tasks;
  $RemindersTable get reminders => attachedDatabase.reminders;
  $SubtasksTable get subtasks => attachedDatabase.subtasks;
  $RewardsTable get rewards => attachedDatabase.rewards;
  $RewardRedemptionsTable get rewardRedemptions =>
      attachedDatabase.rewardRedemptions;
  $UserStatsTable get userStats => attachedDatabase.userStats;
  $AchievementUnlocksTable get achievementUnlocks =>
      attachedDatabase.achievementUnlocks;
  $PlanEntriesTable get planEntries => attachedDatabase.planEntries;
  $PlanSeriesTable get planSeries => attachedDatabase.planSeries;
  $PlanOccurrenceOverridesTable get planOccurrenceOverrides =>
      attachedDatabase.planOccurrenceOverrides;
  $TrackersTable get trackers => attachedDatabase.trackers;
  $TrackerItemsTable get trackerItems => attachedDatabase.trackerItems;
  $HealthProfilesTable get healthProfiles => attachedDatabase.healthProfiles;
  $MealsTable get meals => attachedDatabase.meals;
  BackupDaoManager get managers => BackupDaoManager(this);
}

class BackupDaoManager {
  final _$BackupDaoMixin _db;
  BackupDaoManager(this._db);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db.attachedDatabase, _db.tasks);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db.attachedDatabase, _db.reminders);
  $$SubtasksTableTableManager get subtasks =>
      $$SubtasksTableTableManager(_db.attachedDatabase, _db.subtasks);
  $$RewardsTableTableManager get rewards =>
      $$RewardsTableTableManager(_db.attachedDatabase, _db.rewards);
  $$RewardRedemptionsTableTableManager get rewardRedemptions =>
      $$RewardRedemptionsTableTableManager(
        _db.attachedDatabase,
        _db.rewardRedemptions,
      );
  $$UserStatsTableTableManager get userStats =>
      $$UserStatsTableTableManager(_db.attachedDatabase, _db.userStats);
  $$AchievementUnlocksTableTableManager get achievementUnlocks =>
      $$AchievementUnlocksTableTableManager(
        _db.attachedDatabase,
        _db.achievementUnlocks,
      );
  $$PlanEntriesTableTableManager get planEntries =>
      $$PlanEntriesTableTableManager(_db.attachedDatabase, _db.planEntries);
  $$PlanSeriesTableTableManager get planSeries =>
      $$PlanSeriesTableTableManager(_db.attachedDatabase, _db.planSeries);
  $$PlanOccurrenceOverridesTableTableManager get planOccurrenceOverrides =>
      $$PlanOccurrenceOverridesTableTableManager(
        _db.attachedDatabase,
        _db.planOccurrenceOverrides,
      );
  $$TrackersTableTableManager get trackers =>
      $$TrackersTableTableManager(_db.attachedDatabase, _db.trackers);
  $$TrackerItemsTableTableManager get trackerItems =>
      $$TrackerItemsTableTableManager(_db.attachedDatabase, _db.trackerItems);
  $$HealthProfilesTableTableManager get healthProfiles =>
      $$HealthProfilesTableTableManager(
        _db.attachedDatabase,
        _db.healthProfiles,
      );
  $$MealsTableTableManager get meals =>
      $$MealsTableTableManager(_db.attachedDatabase, _db.meals);
}
