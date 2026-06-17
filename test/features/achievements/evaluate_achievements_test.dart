import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/achievements/data/repositories/achievement_repository_impl.dart';
import 'package:antimager/features/achievements/domain/usecases/evaluate_achievements.dart';
import 'package:antimager/features/gamification/data/repositories/gamification_repository_impl.dart';
import 'package:antimager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:antimager/features/tasks/domain/entities/quadrant.dart';
import 'package:antimager/features/tasks/domain/entities/task_draft.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late EvaluateAchievements evaluate;
  late TaskRepositoryImpl tasks;
  late GamificationRepositoryImpl gamification;
  late AchievementRepositoryImpl achievements;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tasks = TaskRepositoryImpl(db.taskDao);
    gamification = GamificationRepositoryImpl(db.userStatsDao);
    achievements = AchievementRepositoryImpl(db.achievementDao);
    evaluate = EvaluateAchievements(
      achievementRepository: achievements,
      gamificationRepository: gamification,
      taskRepository: tasks,
    );
  });

  tearDown(() => db.close());

  test('unlocks the first-task achievement after one completion', () async {
    final created = await tasks.createTask(
      const TaskDraft(title: 'A', quadrant: Quadrant.doFirst, points: 5),
    );
    await tasks.markCompleted(created.valueOrNull!.id, DateTime(2026, 6, 13));

    final unlocked = await evaluate();
    expect(unlocked.map((d) => d.id), contains('first_task'));
    expect(await achievements.unlockedIds(), contains('first_task'));
  });

  test('is idempotent — re-running does not re-unlock', () async {
    final created = await tasks.createTask(
      const TaskDraft(title: 'A', quadrant: Quadrant.doFirst, points: 5),
    );
    await tasks.markCompleted(created.valueOrNull!.id, DateTime(2026, 6, 13));

    await evaluate();
    final second = await evaluate();
    expect(second, isEmpty);
  });

  test('unlocks points and streak milestones', () async {
    await gamification.addPoints(500);
    await gamification.updateStreak(
      currentStreak: 7,
      longestStreak: 7,
      lastCompletionDate: DateTime(2026, 6, 13),
    );

    final unlocked = (await evaluate()).map((d) => d.id).toSet();
    expect(unlocked, containsAll(['points_500', 'streak_3', 'streak_7']));
    expect(unlocked, isNot(contains('points_1000')));
  });
}
