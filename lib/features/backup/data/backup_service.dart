import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/backup_dao.dart';
import '../../../core/error/failures.dart';
import '../../../core/utils/result.dart';

/// Exports the whole database to a portable JSON string and restores it back
/// (PRD §6.10 — local-first, so this is the only way to back up or move data
/// between devices).
///
/// The format is a flat JSON document carrying every content row. `DateTime`s
/// are stored as `millisecondsSinceEpoch` ints for a lossless round-trip.
/// App settings and the secret AI key are deliberately not included.
class BackupService {
  BackupService(this._db, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  BackupDao get _dao => _db.backupDao;

  /// Marker so an arbitrary picked file can be recognised (and rejected) as a
  /// backup of this app.
  static const String _appMarker = 'antimager';

  /// Bump when the JSON shape changes incompatibly.
  static const int formatVersion = 1;

  /// Serialises the current database to a pretty-printed JSON string.
  Future<Result<String>> export() async {
    try {
      final snap = await _dao.readAll();
      final map = <String, dynamic>{
        'app': _appMarker,
        'formatVersion': formatVersion,
        'exportedAt': _now().toIso8601String(),
        'tasks': snap.tasks.map(_taskToJson).toList(),
        'reminders': snap.reminders.map(_reminderToJson).toList(),
        'subtasks': snap.subtasks.map(_subtaskToJson).toList(),
        'rewards': snap.rewards.map(_rewardToJson).toList(),
        'redemptions': snap.redemptions.map(_redemptionToJson).toList(),
        'userStats':
            snap.userStats == null ? null : _userStatsToJson(snap.userStats!),
        'achievements': snap.achievements.map(_achievementToJson).toList(),
        'planEntries': snap.planEntries.map(_planEntryToJson).toList(),
        'planSeries': snap.planSeries.map(_planSeriesToJson).toList(),
        'planOverrides': snap.planOverrides.map(_planOverrideToJson).toList(),
        'trackers': snap.trackers.map(_trackerToJson).toList(),
        'trackerItems': snap.trackerItems.map(_trackerItemToJson).toList(),
        'healthProfile': snap.healthProfile == null
            ? null
            : _healthProfileToJson(snap.healthProfile!),
        'meals': snap.meals.map(_mealToJson).toList(),
      };
      return success(const JsonEncoder.withIndent('  ').convert(map));
    } catch (e) {
      return failure(DatabaseFailure('Could not export data: $e'));
    }
  }

  /// Parses [jsonString] and atomically replaces all data with its contents.
  /// Returns a [ValidationFailure] if the file isn't a recognisable backup.
  Future<Result<void>> import(String jsonString) async {
    final BackupSnapshot snapshot;
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! Map<String, dynamic> ||
          decoded['app'] != _appMarker ||
          decoded['tasks'] is! List) {
        return failure(
          const ValidationFailure('This file is not an Antimager backup.'),
        );
      }
      snapshot = BackupSnapshot(
        tasks: _list(decoded['tasks'], _taskFromJson),
        reminders: _list(decoded['reminders'], _reminderFromJson),
        subtasks: _list(decoded['subtasks'], _subtaskFromJson),
        rewards: _list(decoded['rewards'], _rewardFromJson),
        redemptions: _list(decoded['redemptions'], _redemptionFromJson),
        userStats: decoded['userStats'] == null
            ? null
            : _userStatsFromJson(decoded['userStats'] as Map<String, dynamic>),
        achievements: _list(decoded['achievements'], _achievementFromJson),
        planEntries: _list(decoded['planEntries'], _planEntryFromJson),
        planSeries: _list(decoded['planSeries'], _planSeriesFromJson),
        planOverrides: _list(decoded['planOverrides'], _planOverrideFromJson),
        trackers: _list(decoded['trackers'], _trackerFromJson),
        trackerItems: _list(decoded['trackerItems'], _trackerItemFromJson),
        healthProfile: decoded['healthProfile'] == null
            ? null
            : _healthProfileFromJson(
                decoded['healthProfile'] as Map<String, dynamic>),
        meals: _list(decoded['meals'], _mealFromJson),
      );
    } on FormatException {
      return failure(
        const ValidationFailure('The selected file is not valid JSON.'),
      );
    } catch (e) {
      return failure(ValidationFailure('The backup file is corrupt: $e'));
    }

    try {
      await _dao.replaceAll(snapshot);
      return success(null);
    } catch (e) {
      return failure(DatabaseFailure('Could not restore data: $e'));
    }
  }

  // --- row <-> json -------------------------------------------------------

  List<T> _list<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) map,
  ) =>
      (raw as List? ?? const [])
          .map((e) => map(e as Map<String, dynamic>))
          .toList();

  static int? _ms(DateTime? d) => d?.millisecondsSinceEpoch;

  /// Reads a JSON number as a double (it may decode as int or double, or null).
  static double? _num(dynamic v) => (v as num?)?.toDouble();
  static DateTime? _date(dynamic v) =>
      v == null ? null : DateTime.fromMillisecondsSinceEpoch(v as int);
  static DateTime _dateReq(dynamic v) =>
      DateTime.fromMillisecondsSinceEpoch(v as int);

  Map<String, dynamic> _taskToJson(TaskRow t) => {
        'id': t.id,
        'title': t.title,
        'description': t.description,
        'quadrant': t.quadrant,
        'deadline': _ms(t.deadline),
        'points': t.points,
        'status': t.status,
        'recurrence': t.recurrence,
        'penaltyApplied': t.penaltyApplied,
        'createdAt': _ms(t.createdAt),
        'updatedAt': _ms(t.updatedAt),
        'completedAt': _ms(t.completedAt),
      };

  TaskRow _taskFromJson(Map<String, dynamic> j) => TaskRow(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String?,
        quadrant: j['quadrant'] as int,
        deadline: _date(j['deadline']),
        points: j['points'] as int,
        status: (j['status'] as int?) ?? 0,
        recurrence: (j['recurrence'] as int?) ?? 0,
        penaltyApplied: (j['penaltyApplied'] as bool?) ?? false,
        createdAt: _dateReq(j['createdAt']),
        updatedAt: _dateReq(j['updatedAt']),
        completedAt: _date(j['completedAt']),
      );

  Map<String, dynamic> _reminderToJson(ReminderRow r) => {
        'id': r.id,
        'taskId': r.taskId,
        'remindAt': _ms(r.remindAt),
        'notificationId': r.notificationId,
        'isDefault': r.isDefault,
      };

  ReminderRow _reminderFromJson(Map<String, dynamic> j) => ReminderRow(
        id: j['id'] as String,
        taskId: j['taskId'] as String,
        remindAt: _dateReq(j['remindAt']),
        notificationId: j['notificationId'] as int,
        isDefault: (j['isDefault'] as bool?) ?? false,
      );

  Map<String, dynamic> _subtaskToJson(SubtaskRow s) => {
        'id': s.id,
        'taskId': s.taskId,
        'title': s.title,
        'done': s.done,
        'position': s.position,
        'createdAt': _ms(s.createdAt),
      };

  SubtaskRow _subtaskFromJson(Map<String, dynamic> j) => SubtaskRow(
        id: j['id'] as String,
        taskId: j['taskId'] as String,
        title: j['title'] as String,
        done: (j['done'] as bool?) ?? false,
        position: (j['position'] as int?) ?? 0,
        createdAt: _dateReq(j['createdAt']),
      );

  Map<String, dynamic> _rewardToJson(RewardRow r) => {
        'id': r.id,
        'name': r.name,
        'description': r.description,
        'cost': r.cost,
        'createdAt': _ms(r.createdAt),
      };

  RewardRow _rewardFromJson(Map<String, dynamic> j) => RewardRow(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String?,
        cost: j['cost'] as int,
        createdAt: _dateReq(j['createdAt']),
      );

  Map<String, dynamic> _redemptionToJson(RewardRedemptionRow r) => {
        'id': r.id,
        'rewardId': r.rewardId,
        'rewardName': r.rewardName,
        'cost': r.cost,
        'redeemedAt': _ms(r.redeemedAt),
      };

  RewardRedemptionRow _redemptionFromJson(Map<String, dynamic> j) =>
      RewardRedemptionRow(
        id: j['id'] as String,
        rewardId: j['rewardId'] as String?,
        rewardName: j['rewardName'] as String,
        cost: j['cost'] as int,
        redeemedAt: _dateReq(j['redeemedAt']),
      );

  Map<String, dynamic> _planEntryToJson(PlanEntryRow e) => {
        'id': e.id,
        'date': _ms(e.date),
        'startMinute': e.startMinute,
        'endMinute': e.endMinute,
        'title': e.title,
        'note': e.note,
        'done': e.done,
        'colorIndex': e.colorIndex,
        'reminderFired': e.reminderFired,
        'latitude': e.latitude,
        'longitude': e.longitude,
        'locationName': e.locationName,
        'link': e.link,
        'createdAt': _ms(e.createdAt),
      };

  PlanEntryRow _planEntryFromJson(Map<String, dynamic> j) => PlanEntryRow(
        id: j['id'] as String,
        date: _dateReq(j['date']),
        startMinute: j['startMinute'] as int,
        endMinute: j['endMinute'] as int?,
        title: j['title'] as String,
        note: j['note'] as String?,
        done: (j['done'] as bool?) ?? false,
        colorIndex: (j['colorIndex'] as int?) ?? 0,
        reminderFired: (j['reminderFired'] as bool?) ?? false,
        latitude: _num(j['latitude']),
        longitude: _num(j['longitude']),
        locationName: j['locationName'] as String?,
        link: j['link'] as String?,
        createdAt: _dateReq(j['createdAt']),
      );

  Map<String, dynamic> _planSeriesToJson(PlanSeriesRow s) => {
        'id': s.id,
        'startMinute': s.startMinute,
        'endMinute': s.endMinute,
        'title': s.title,
        'note': s.note,
        'colorIndex': s.colorIndex,
        'latitude': s.latitude,
        'longitude': s.longitude,
        'locationName': s.locationName,
        'link': s.link,
        'frequency': s.frequency,
        'interval': s.interval,
        'weekdayMask': s.weekdayMask,
        'startDate': _ms(s.startDate),
        'untilDate': s.untilDate == null ? null : _ms(s.untilDate!),
        'active': s.active,
        'createdAt': _ms(s.createdAt),
      };

  PlanSeriesRow _planSeriesFromJson(Map<String, dynamic> j) => PlanSeriesRow(
        id: j['id'] as String,
        startMinute: j['startMinute'] as int,
        endMinute: j['endMinute'] as int?,
        title: j['title'] as String,
        note: j['note'] as String?,
        colorIndex: (j['colorIndex'] as int?) ?? 0,
        latitude: _num(j['latitude']),
        longitude: _num(j['longitude']),
        locationName: j['locationName'] as String?,
        link: j['link'] as String?,
        frequency: j['frequency'] as int,
        interval: (j['interval'] as int?) ?? 1,
        weekdayMask: (j['weekdayMask'] as int?) ?? 0,
        startDate: _dateReq(j['startDate']),
        untilDate: _date(j['untilDate']),
        active: (j['active'] as bool?) ?? true,
        createdAt: _dateReq(j['createdAt']),
      );

  Map<String, dynamic> _planOverrideToJson(PlanOccurrenceOverrideRow o) => {
        'id': o.id,
        'seriesId': o.seriesId,
        'originalDate': _ms(o.originalDate),
        'cancelled': o.cancelled,
        'done': o.done,
        'reminderFired': o.reminderFired,
        'startMinute': o.startMinute,
        'endMinute': o.endMinute,
        'title': o.title,
        'note': o.note,
        'colorIndex': o.colorIndex,
        'latitude': o.latitude,
        'longitude': o.longitude,
        'locationName': o.locationName,
        'link': o.link,
        'createdAt': _ms(o.createdAt),
      };

  PlanOccurrenceOverrideRow _planOverrideFromJson(Map<String, dynamic> j) =>
      PlanOccurrenceOverrideRow(
        id: j['id'] as String,
        seriesId: j['seriesId'] as String,
        originalDate: _dateReq(j['originalDate']),
        cancelled: (j['cancelled'] as bool?) ?? false,
        done: (j['done'] as bool?) ?? false,
        reminderFired: (j['reminderFired'] as bool?) ?? false,
        startMinute: j['startMinute'] as int?,
        endMinute: j['endMinute'] as int?,
        title: j['title'] as String?,
        note: j['note'] as String?,
        colorIndex: j['colorIndex'] as int?,
        latitude: _num(j['latitude']),
        longitude: _num(j['longitude']),
        locationName: j['locationName'] as String?,
        link: j['link'] as String?,
        createdAt: _dateReq(j['createdAt']),
      );

  Map<String, dynamic> _trackerToJson(TrackerRow t) => {
        'id': t.id,
        'title': t.title,
        'note': t.note,
        'category': t.category,
        'archived': t.archived,
        'doneCount': t.doneCount,
        'totalCount': t.totalCount,
        'createdAt': _ms(t.createdAt),
        'updatedAt': _ms(t.updatedAt),
      };

  TrackerRow _trackerFromJson(Map<String, dynamic> j) => TrackerRow(
        id: j['id'] as String,
        title: j['title'] as String,
        note: j['note'] as String?,
        category: (j['category'] as int?) ?? 0,
        archived: (j['archived'] as bool?) ?? false,
        doneCount: (j['doneCount'] as int?) ?? 0,
        totalCount: (j['totalCount'] as int?) ?? 0,
        createdAt: _dateReq(j['createdAt']),
        updatedAt: _dateReq(j['updatedAt']),
      );

  Map<String, dynamic> _trackerItemToJson(TrackerItemRow i) => {
        'id': i.id,
        'trackerId': i.trackerId,
        'title': i.title,
        'done': i.done,
        'sortOrder': i.sortOrder,
        'createdAt': _ms(i.createdAt),
      };

  TrackerItemRow _trackerItemFromJson(Map<String, dynamic> j) => TrackerItemRow(
        id: j['id'] as String,
        trackerId: j['trackerId'] as String,
        title: j['title'] as String,
        done: (j['done'] as bool?) ?? false,
        sortOrder: (j['sortOrder'] as int?) ?? 0,
        createdAt: _dateReq(j['createdAt']),
      );

  Map<String, dynamic> _healthProfileToJson(HealthProfileRow p) => {
        'id': p.id,
        'gender': p.gender,
        'heightCm': p.heightCm,
        'weightKg': p.weightKg,
        'useLocation': p.useLocation,
        'updatedAt': _ms(p.updatedAt),
      };

  HealthProfileRow _healthProfileFromJson(Map<String, dynamic> j) =>
      HealthProfileRow(
        id: (j['id'] as int?) ?? 1,
        gender: (j['gender'] as int?) ?? 0,
        heightCm: _num(j['heightCm']) ?? 0,
        weightKg: _num(j['weightKg']) ?? 0,
        useLocation: (j['useLocation'] as bool?) ?? false,
        updatedAt: _dateReq(j['updatedAt']),
      );

  Map<String, dynamic> _mealToJson(MealRow m) => {
        'mealType': m.mealType,
        'title': m.title,
        'description': m.description,
        'calories': m.calories,
        'proteinG': m.proteinG,
        'carbsG': m.carbsG,
        'fatG': m.fatG,
        'updatedAt': _ms(m.updatedAt),
      };

  MealRow _mealFromJson(Map<String, dynamic> j) => MealRow(
        mealType: j['mealType'] as int,
        title: j['title'] as String,
        description: j['description'] as String?,
        calories: (j['calories'] as int?) ?? 0,
        proteinG: _num(j['proteinG']) ?? 0,
        carbsG: _num(j['carbsG']) ?? 0,
        fatG: _num(j['fatG']) ?? 0,
        updatedAt: _dateReq(j['updatedAt']),
      );

  Map<String, dynamic> _achievementToJson(AchievementUnlockRow a) => {
        'id': a.id,
        'unlockedAt': _ms(a.unlockedAt),
      };

  AchievementUnlockRow _achievementFromJson(Map<String, dynamic> j) =>
      AchievementUnlockRow(
        id: j['id'] as String,
        unlockedAt: _dateReq(j['unlockedAt']),
      );

  Map<String, dynamic> _userStatsToJson(UserStatsRow s) => {
        'id': s.id,
        'totalPoints': s.totalPoints,
        'currentStreak': s.currentStreak,
        'longestStreak': s.longestStreak,
        'lastCompletionDate': _ms(s.lastCompletionDate),
        'streakFreezes': s.streakFreezes,
      };

  UserStatsRow _userStatsFromJson(Map<String, dynamic> j) => UserStatsRow(
        id: (j['id'] as int?) ?? 1,
        totalPoints: (j['totalPoints'] as int?) ?? 0,
        currentStreak: (j['currentStreak'] as int?) ?? 0,
        longestStreak: (j['longestStreak'] as int?) ?? 0,
        lastCompletionDate: _date(j['lastCompletionDate']),
        streakFreezes: (j['streakFreezes'] as int?) ?? 0,
      );
}
