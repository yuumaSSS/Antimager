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
        'planTemplates':
            snap.planTemplates.map(_planTemplateToJson).toList(),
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
        planTemplates:
            _list(decoded['planTemplates'], _planTemplateFromJson),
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
        'templateId': e.templateId,
        'skipped': e.skipped,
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
        templateId: j['templateId'] as String?,
        skipped: (j['skipped'] as bool?) ?? false,
        createdAt: _dateReq(j['createdAt']),
      );

  Map<String, dynamic> _planTemplateToJson(PlanTemplateRow t) => {
        'id': t.id,
        'startMinute': t.startMinute,
        'endMinute': t.endMinute,
        'title': t.title,
        'note': t.note,
        'colorIndex': t.colorIndex,
        'recurrence': t.recurrence,
        'intervalDays': t.intervalDays,
        'weekdayMask': t.weekdayMask,
        'startDate': _ms(t.startDate),
        'endDate': t.endDate == null ? null : _ms(t.endDate!),
        'active': t.active,
        'createdAt': _ms(t.createdAt),
      };

  PlanTemplateRow _planTemplateFromJson(Map<String, dynamic> j) =>
      PlanTemplateRow(
        id: j['id'] as String,
        startMinute: j['startMinute'] as int,
        endMinute: j['endMinute'] as int?,
        title: j['title'] as String,
        note: j['note'] as String?,
        colorIndex: (j['colorIndex'] as int?) ?? 0,
        recurrence: j['recurrence'] as int,
        intervalDays: (j['intervalDays'] as int?) ?? 1,
        weekdayMask: (j['weekdayMask'] as int?) ?? 0,
        startDate: _dateReq(j['startDate']),
        endDate: j['endDate'] == null ? null : _dateReq(j['endDate']),
        active: (j['active'] as bool?) ?? true,
        createdAt: _dateReq(j['createdAt']),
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
