import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/daily_plan/data/repositories/daily_plan_repository_impl.dart';
import 'package:antimager/features/daily_plan/domain/entities/plan_entry.dart';
import 'package:antimager/features/daily_plan/domain/usecases/sync_plan_streak.dart';
import 'package:antimager/features/gamification/data/repositories/gamification_repository_impl.dart';
import 'package:antimager/features/gamification/domain/services/streak_calculator.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DailyPlanRepositoryImpl plans;
  late GamificationRepositoryImpl gamification;
  late SyncPlanStreak sync;
  final now = DateTime(2026, 6, 16, 20);
  final today = DateTime(2026, 6, 16);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    plans = DailyPlanRepositoryImpl(db.dailyPlanDao);
    gamification = GamificationRepositoryImpl(db.userStatsDao);
    sync = SyncPlanStreak(
      planRepository: plans,
      gamificationRepository: gamification,
      streakCalculator: const StreakCalculator(),
    );
  });

  tearDown(() => db.close());

  Future<List<String>> addEntries(int count) async {
    final ids = <String>[];
    for (var i = 0; i < count; i++) {
      final created = await plans.addEntry(PlanEntryDraft(
          date: today, startMinute: 540 + i * 60, title: 'Block $i'));
      ids.add(created.valueOrNull!.id);
    }
    return ids;
  }

  Future<int> streak() async =>
      (await gamification.getStats()).valueOrNull!.currentStreak;

  test('earns the day once completion reaches 90%', () async {
    final ids = await addEntries(10);
    for (final id in ids.take(8)) {
      await plans.setDone(id, true);
    }
    await sync(now: now);
    expect(await streak(), 0); // 80% — not yet

    await plans.setDone(ids[8], true);
    await sync(now: now);
    expect(await streak(), 1); // 90% — earned

    await plans.setDone(ids[9], true);
    await sync(now: now);
    expect(await streak(), 1); // same day counts once
  });

  test('an empty plan earns nothing', () async {
    await sync(now: now);
    expect(await streak(), 0);
  });

  test('takes the day back when it drops under the threshold', () async {
    final ids = await addEntries(2);
    for (final id in ids) {
      await plans.setDone(id, true);
    }
    await sync(now: now);
    expect(await streak(), 1);

    await plans.setDone(ids.first, false);
    await sync(now: now);
    expect(await streak(), 0);

    // Re-completing the same day earns it again.
    await plans.setDone(ids.first, true);
    await sync(now: now);
    expect(await streak(), 1);
  });

  test('a fully planned day extends yesterday\'s streak', () async {
    final yesterday = today.subtract(const Duration(days: 1));
    await gamification.updateStreak(
      currentStreak: 3,
      longestStreak: 5,
      lastCompletionDate: yesterday,
    );

    final ids = await addEntries(1);
    await plans.setDone(ids.single, true);
    await sync(now: now);

    final stats = (await gamification.getStats()).valueOrNull!;
    expect(stats.currentStreak, 4);
    expect(stats.longestStreak, 5);
  });
}
