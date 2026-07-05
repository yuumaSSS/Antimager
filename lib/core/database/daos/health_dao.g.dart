// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_dao.dart';

// ignore_for_file: type=lint
mixin _$HealthDaoMixin on DatabaseAccessor<AppDatabase> {
  $HealthProfilesTable get healthProfiles => attachedDatabase.healthProfiles;
  $MealsTable get meals => attachedDatabase.meals;
  HealthDaoManager get managers => HealthDaoManager(this);
}

class HealthDaoManager {
  final _$HealthDaoMixin _db;
  HealthDaoManager(this._db);
  $$HealthProfilesTableTableManager get healthProfiles =>
      $$HealthProfilesTableTableManager(
        _db.attachedDatabase,
        _db.healthProfiles,
      );
  $$MealsTableTableManager get meals =>
      $$MealsTableTableManager(_db.attachedDatabase, _db.meals);
}
