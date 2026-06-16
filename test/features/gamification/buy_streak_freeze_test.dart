import 'package:antimager/core/constants/app_constants.dart';
import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/gamification/data/repositories/gamification_repository_impl.dart';
import 'package:antimager/features/gamification/domain/usecases/buy_streak_freeze.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late GamificationRepositoryImpl gamification;
  late BuyStreakFreeze buy;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gamification = GamificationRepositoryImpl(db.userStatsDao);
    buy = BuyStreakFreeze(gamification);
  });

  tearDown(() => db.close());

  test('buying a freeze deducts points and increments the count', () async {
    await gamification.addPoints(AppConstants.streakFreezeCost + 10);

    final result = await buy();
    expect(result.isSuccess, isTrue);

    final stats = (await gamification.getStats()).valueOrNull!;
    expect(stats.streakFreezes, 1);
    expect(stats.totalPoints, 10);
  });

  test('fails when the user cannot afford it', () async {
    await gamification.addPoints(AppConstants.streakFreezeCost - 1);
    final result = await buy();
    expect(result.isFailure, isTrue);
    expect((await gamification.getStats()).valueOrNull!.streakFreezes, 0);
  });

  test('fails at the freeze cap', () async {
    await gamification.addPoints(AppConstants.streakFreezeCost * 10);
    for (var i = 0; i < AppConstants.maxStreakFreezes; i++) {
      expect((await buy()).isSuccess, isTrue);
    }
    expect((await buy()).isFailure, isTrue);
    expect(
      (await gamification.getStats()).valueOrNull!.streakFreezes,
      AppConstants.maxStreakFreezes,
    );
  });
}
