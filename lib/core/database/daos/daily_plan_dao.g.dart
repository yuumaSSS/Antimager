// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_plan_dao.dart';

// ignore_for_file: type=lint
mixin _$DailyPlanDaoMixin on DatabaseAccessor<AppDatabase> {
  $PlanEntriesTable get planEntries => attachedDatabase.planEntries;
  DailyPlanDaoManager get managers => DailyPlanDaoManager(this);
}

class DailyPlanDaoManager {
  final _$DailyPlanDaoMixin _db;
  DailyPlanDaoManager(this._db);
  $$PlanEntriesTableTableManager get planEntries =>
      $$PlanEntriesTableTableManager(_db.attachedDatabase, _db.planEntries);
}
