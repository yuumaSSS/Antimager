import 'package:antimager/features/gamification/domain/entities/user_stats.dart';
import 'package:antimager/features/gamification/domain/services/streak_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calc = StreakCalculator();
  final day1 = DateTime(2026, 6, 10, 9);
  final day2 = DateTime(2026, 6, 11, 20);
  final day3 = DateTime(2026, 6, 12, 8);

  group('StreakCalculator.registerCompletion', () {
    test('first completion starts streak at 1', () {
      final result = calc.registerCompletion(const UserStats(), day1);
      expect(result.currentStreak, 1);
      expect(result.longestStreak, 1);
      expect(result.lastCompletionDate, DateTime(2026, 6, 10));
    });

    test('completing again the same day does not change the streak', () {
      var stats = calc.registerCompletion(const UserStats(), day1);
      stats = calc.registerCompletion(stats, DateTime(2026, 6, 10, 23));
      expect(stats.currentStreak, 1);
    });

    test('consecutive days increment the streak', () {
      var stats = calc.registerCompletion(const UserStats(), day1);
      stats = calc.registerCompletion(stats, day2);
      stats = calc.registerCompletion(stats, day3);
      expect(stats.currentStreak, 3);
      expect(stats.longestStreak, 3);
    });

    test('a gap of two or more days restarts the streak at 1', () {
      var stats = calc.registerCompletion(const UserStats(), day1);
      stats = calc.registerCompletion(stats, day2); // streak 2
      final afterGap =
          calc.registerCompletion(stats, DateTime(2026, 6, 15));
      expect(afterGap.currentStreak, 1);
      // longest is preserved.
      expect(afterGap.longestStreak, 2);
    });
  });

  group('StreakCalculator.unregisterCompletion', () {
    test('is a no-op when nothing was registered today', () {
      final stats = calc.registerCompletion(const UserStats(), day1);
      expect(identical(calc.unregisterCompletion(stats, day2), stats), isTrue);
      expect(
        identical(calc.unregisterCompletion(const UserStats(), day1),
            const UserStats()),
        isTrue,
      );
    });

    test('rolls a continued streak back to yesterday', () {
      var stats = calc.registerCompletion(const UserStats(), day1);
      stats = calc.registerCompletion(stats, day2); // streak 2
      final reverted = calc.unregisterCompletion(stats, day2);
      expect(reverted.currentStreak, 1);
      expect(reverted.lastCompletionDate, DateTime(2026, 6, 10));
      // Re-earning the day counts as a normal advance again.
      expect(calc.registerCompletion(reverted, day2).currentStreak, 2);
    });

    test('reverts a first-ever registration to zero', () {
      final stats = calc.registerCompletion(const UserStats(), day1);
      final reverted = calc.unregisterCompletion(stats, day1);
      expect(reverted.currentStreak, 0);
      expect(calc.effectiveStreak(reverted, day1), 0);
      expect(calc.registerCompletion(reverted, day1).currentStreak, 1);
    });
  });

  group('StreakCalculator.effectiveStreak', () {
    test('is 0 when there is no completion yet', () {
      expect(calc.effectiveStreak(const UserStats(), day1), 0);
    });

    test('keeps the streak when last completion was today or yesterday', () {
      final stats = calc.registerCompletion(const UserStats(), day2);
      expect(calc.effectiveStreak(stats, day2), 1);
      expect(calc.effectiveStreak(stats, day3), 1);
    });

    test('breaks the streak after a full missed day', () {
      final stats = calc.registerCompletion(const UserStats(), day1);
      expect(calc.effectiveStreak(stats, DateTime(2026, 6, 13)), 0);
    });

    test('a freeze keeps the streak alive across one missed day', () {
      // Completed day1 (streak 1), now it's day3 — one full day (day2) missed.
      final stats =
          calc.registerCompletion(const UserStats(), day1).copyWith(
                streakFreezes: 1,
              );
      expect(calc.effectiveStreak(stats, DateTime(2026, 6, 12)), 1);
      // Two missed days with only one freeze breaks it.
      expect(calc.effectiveStreak(stats, DateTime(2026, 6, 13)), 0);
    });
  });

  group('StreakCalculator.maintain', () {
    test('is a no-op when completed today or yesterday', () {
      final stats = calc.registerCompletion(const UserStats(), day2);
      expect(identical(calc.maintain(stats, day3), stats), isTrue);
    });

    test('consumes a freeze and advances the date to survive a missed day', () {
      final stats = calc
          .registerCompletion(const UserStats(), day1)
          .copyWith(streakFreezes: 2); // streak 1, 2 freezes
      // day3 = one missed day (day2).
      final maintained = calc.maintain(stats, day3);
      expect(maintained.streakFreezes, 1);
      expect(maintained.currentStreak, 1);
      // Treated as if completed yesterday so it stays alive today.
      expect(maintained.lastCompletionDate, DateTime(2026, 6, 11));
      expect(calc.effectiveStreak(maintained, day3), 1);
    });

    test('never burns freezes protecting a zero streak', () {
      final stats = calc
          .registerCompletion(const UserStats(), day1)
          .copyWith(streakFreezes: 2);
      final reverted = calc.unregisterCompletion(stats, day1); // streak 0
      final maintained = calc.maintain(reverted, day3);
      expect(identical(maintained, reverted), isTrue);
      expect(maintained.streakFreezes, 2);
    });

    test('resets the streak when freezes cannot cover the gap', () {
      final stats = calc.registerCompletion(const UserStats(), day1); // 0 freezes
      final maintained = calc.maintain(stats, DateTime(2026, 6, 13));
      expect(maintained.currentStreak, 0);
      expect(maintained.streakFreezes, 0);
    });
  });
}
