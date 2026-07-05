import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/core/database/daos/backup_dao.dart';
import 'package:antimager/features/backup/data/backup_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.fromMillisecondsSinceEpoch(1700000000000);

  BackupSnapshot seed() => BackupSnapshot(
        tasks: [
          TaskRow(
            id: 't1',
            title: 'Write report',
            description: 'the big one',
            quadrant: 0,
            deadline: now,
            points: 5,
            status: 0,
            recurrence: 1,
            penaltyApplied: false,
            createdAt: now,
            updatedAt: now,
            completedAt: null,
          ),
        ],
        reminders: [
          ReminderRow(
            id: 'r1',
            taskId: 't1',
            remindAt: now,
            notificationId: 42,
            isDefault: true,
          ),
        ],
        subtasks: [
          SubtaskRow(
            id: 's1',
            taskId: 't1',
            title: 'Outline',
            done: true,
            position: 0,
            createdAt: now,
          ),
        ],
        rewards: [
          RewardRow(
            id: 'w1',
            name: 'Coffee',
            description: null,
            cost: 10,
            createdAt: now,
          ),
        ],
        redemptions: [
          RewardRedemptionRow(
            id: 'x1',
            rewardId: 'w1',
            rewardName: 'Coffee',
            cost: 10,
            redeemedAt: now,
          ),
        ],
        userStats: UserStatsRow(
          id: 1,
          totalPoints: 55,
          currentStreak: 3,
          longestStreak: 7,
          lastCompletionDate: now,
          streakFreezes: 2,
        ),
        achievements: [
          AchievementUnlockRow(id: 'first_task', unlockedAt: now),
        ],
        planEntries: [
          PlanEntryRow(
            id: 'p1',
            date: now,
            startMinute: 540,
            endMinute: 600,
            title: 'Deep work',
            note: 'the report',
            done: false,
            colorIndex: 2,
            reminderFired: false,
            latitude: -6.2088,
            longitude: 106.8456,
            locationName: 'Office',
            createdAt: now,
          ),
        ],
        planSeries: [
          PlanSeriesRow(
            id: 'ser1',
            startMinute: 420,
            endMinute: 480,
            title: 'Morning workout',
            note: null,
            colorIndex: 2,
            frequency: 1, // weekly
            interval: 2,
            weekdayMask: 0x15, // Mon/Wed/Fri
            startDate: now,
            untilDate: null,
            active: true,
            createdAt: now,
          ),
        ],
        planOverrides: [
          PlanOccurrenceOverrideRow(
            id: 'ovr1',
            seriesId: 'ser1',
            originalDate: now,
            cancelled: false,
            done: true,
            reminderFired: true,
            startMinute: null,
            endMinute: null,
            title: 'Long workout',
            note: null,
            colorIndex: null,
            createdAt: now,
          ),
        ],
        healthProfile: HealthProfileRow(
          id: 1,
          gender: 1,
          heightCm: 165,
          weightKg: 62.5,
          useLocation: true,
          updatedAt: now,
        ),
        meals: [
          MealRow(
            mealType: 0,
            title: 'Oatmeal with banana',
            description: 'One bowl, one banana',
            calories: 350,
            proteinG: 12,
            carbsG: 60,
            fatG: 8,
            updatedAt: now,
          ),
        ],
      );

  test('export then import round-trips every table losslessly', () async {
    final src = AppDatabase.forTesting(NativeDatabase.memory());
    await src.backupDao.replaceAll(seed());

    final exported = await BackupService(src).export();
    expect(exported.isSuccess, isTrue);
    final json = exported.valueOrNull!;

    final dst = AppDatabase.forTesting(NativeDatabase.memory());
    final imported = await BackupService(dst).import(json);
    expect(imported.isSuccess, isTrue);

    final snap = await dst.backupDao.readAll();
    expect(snap.tasks.single.title, 'Write report');
    expect(snap.tasks.single.deadline, now);
    expect(snap.tasks.single.points, 5);
    expect(snap.tasks.single.recurrence, 1);
    expect(snap.reminders.single.notificationId, 42);
    expect(snap.reminders.single.isDefault, isTrue);
    expect(snap.subtasks.single.title, 'Outline');
    expect(snap.subtasks.single.done, isTrue);
    expect(snap.achievements.single.id, 'first_task');
    expect(snap.planEntries.single.title, 'Deep work');
    expect(snap.planEntries.single.startMinute, 540);
    expect(snap.planEntries.single.endMinute, 600);
    expect(snap.planEntries.single.latitude, -6.2088);
    expect(snap.planEntries.single.longitude, 106.8456);
    expect(snap.planEntries.single.locationName, 'Office');
    expect(snap.planSeries.single.title, 'Morning workout');
    expect(snap.planSeries.single.frequency, 1);
    expect(snap.planSeries.single.interval, 2);
    expect(snap.planSeries.single.weekdayMask, 0x15);
    expect(snap.planSeries.single.startDate, now);
    expect(snap.planOverrides.single.seriesId, 'ser1');
    expect(snap.planOverrides.single.done, isTrue);
    expect(snap.planOverrides.single.reminderFired, isTrue);
    expect(snap.planOverrides.single.title, 'Long workout');
    expect(snap.rewards.single.name, 'Coffee');
    expect(snap.redemptions.single.cost, 10);
    expect(snap.userStats!.totalPoints, 55);
    expect(snap.userStats!.currentStreak, 3);
    expect(snap.userStats!.lastCompletionDate, now);
    expect(snap.userStats!.streakFreezes, 2);
    expect(snap.healthProfile!.gender, 1);
    expect(snap.healthProfile!.heightCm, 165);
    expect(snap.healthProfile!.weightKg, 62.5);
    expect(snap.meals.single.mealType, 0);
    expect(snap.meals.single.title, 'Oatmeal with banana');
    expect(snap.meals.single.calories, 350);
    expect(snap.meals.single.proteinG, 12);

    await src.close();
    await dst.close();
  });

  test('import replaces existing data rather than merging', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    // Pre-existing data that must be wiped by the restore.
    await db.backupDao.replaceAll(
      BackupSnapshot(
        tasks: [
          TaskRow(
            id: 'old',
            title: 'Stale',
            description: null,
            quadrant: 1,
            deadline: null,
            points: 1,
            status: 0,
            recurrence: 0,
            penaltyApplied: false,
            createdAt: now,
            updatedAt: now,
            completedAt: null,
          ),
        ],
        reminders: const [],
        subtasks: const [],
        rewards: const [],
        redemptions: const [],
        userStats: null,
      ),
    );

    final src = AppDatabase.forTesting(NativeDatabase.memory());
    await src.backupDao.replaceAll(seed());
    final json = (await BackupService(src).export()).valueOrNull!;

    await BackupService(db).import(json);

    final snap = await db.backupDao.readAll();
    expect(snap.tasks.map((t) => t.id), ['t1']);
    await src.close();
    await db.close();
  });

  test('rejects a file that is not an Antimager backup', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final result = await BackupService(db).import('{"app":"something-else"}');
    expect(result.isFailure, isTrue);

    final bad = await BackupService(db).import('not json at all');
    expect(bad.isFailure, isTrue);
    await db.close();
  });
}
