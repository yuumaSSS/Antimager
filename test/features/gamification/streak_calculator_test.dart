import 'package:anti_mager/features/gamification/domain/entities/user_stats.dart';
import 'package:anti_mager/features/gamification/domain/services/streak_calculator.dart';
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
  });
}
