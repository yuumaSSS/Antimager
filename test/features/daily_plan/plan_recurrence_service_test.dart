import 'package:antimager/features/daily_plan/domain/entities/recurrence_rule.dart';
import 'package:antimager/features/daily_plan/domain/services/plan_recurrence_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const svc = PlanRecurrenceService();

  // 2026-06-01 is a Monday (used as a convenient weekly anchor below).
  final monday = DateTime(2026, 6, 1);

  group('sanity', () {
    test('2026-06-01 is a Monday', () {
      expect(monday.weekday, DateTime.monday);
    });
  });

  group('daily', () {
    test('interval 1 occurs every day from the start', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        startDate: monday,
      );
      for (var i = 0; i < 10; i++) {
        expect(svc.occursOn(rule, monday.add(Duration(days: i))), isTrue);
      }
    });

    test('does not occur before the start date', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        startDate: monday,
      );
      expect(svc.occursOn(rule, DateTime(2026, 5, 31)), isFalse);
    });

    test('interval 2 occurs every other day, anchored to the start', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        interval: 2,
        startDate: monday,
      );
      expect(svc.occursOn(rule, DateTime(2026, 6, 1)), isTrue);
      expect(svc.occursOn(rule, DateTime(2026, 6, 2)), isFalse);
      expect(svc.occursOn(rule, DateTime(2026, 6, 3)), isTrue);
      expect(svc.occursOn(rule, DateTime(2026, 6, 4)), isFalse);
      expect(svc.occursOn(rule, DateTime(2026, 6, 5)), isTrue);
    });

    test('ignores time-of-day on the queried date', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        interval: 2,
        startDate: DateTime(2026, 6, 1, 9, 30),
      );
      expect(svc.occursOn(rule, DateTime(2026, 6, 3, 23, 59)), isTrue);
    });

    test('respects an inclusive until bound', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        startDate: monday,
        until: DateTime(2026, 6, 5),
      );
      expect(svc.occursOn(rule, DateTime(2026, 6, 5)), isTrue);
      expect(svc.occursOn(rule, DateTime(2026, 6, 6)), isFalse);
    });
  });

  group('weekly', () {
    test('class timetable on Mon/Wed/Fri', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.weekly,
        weekdayMask: RecurrenceRule.maskFromWeekdays({1, 3, 5}),
        startDate: monday,
      );
      expect(svc.occursOn(rule, DateTime(2026, 6, 1)), isTrue); // Mon
      expect(svc.occursOn(rule, DateTime(2026, 6, 2)), isFalse); // Tue
      expect(svc.occursOn(rule, DateTime(2026, 6, 3)), isTrue); // Wed
      expect(svc.occursOn(rule, DateTime(2026, 6, 4)), isFalse); // Thu
      expect(svc.occursOn(rule, DateTime(2026, 6, 5)), isTrue); // Fri
      expect(svc.occursOn(rule, DateTime(2026, 6, 6)), isFalse); // Sat
      expect(svc.occursOn(rule, DateTime(2026, 6, 8)), isTrue); // next Mon
    });

    test('work week Mon–Fri', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.weekly,
        weekdayMask: RecurrenceRule.maskFromWeekdays({1, 2, 3, 4, 5}),
        startDate: monday,
      );
      final occ = svc.occurrencesBetween(
        rule,
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 7),
      );
      expect(occ, [
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 2),
        DateTime(2026, 6, 3),
        DateTime(2026, 6, 4),
        DateTime(2026, 6, 5),
      ]);
    });

    test('biweekly (interval 2) skips the in-between week', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.weekly,
        interval: 2,
        weekdayMask: RecurrenceRule.maskFromWeekdays({1}), // Monday
        startDate: monday,
      );
      expect(svc.occursOn(rule, DateTime(2026, 6, 1)), isTrue); // week 0
      expect(svc.occursOn(rule, DateTime(2026, 6, 8)), isFalse); // week 1
      expect(svc.occursOn(rule, DateTime(2026, 6, 15)), isTrue); // week 2
      expect(svc.occursOn(rule, DateTime(2026, 6, 22)), isFalse); // week 3
      expect(svc.occursOn(rule, DateTime(2026, 6, 29)), isTrue); // week 4
    });

    test('week counting anchors on the start week even mid-week', () {
      // Starts Wednesday; weekly on Monday. The first Monday is the NEXT week.
      final rule = RecurrenceRule(
        frequency: PlanFrequency.weekly,
        weekdayMask: RecurrenceRule.maskFromWeekdays({1}),
        startDate: DateTime(2026, 6, 3), // Wednesday
      );
      expect(svc.occursOn(rule, DateTime(2026, 6, 1)), isFalse); // before start
      expect(svc.occursOn(rule, DateTime(2026, 6, 8)), isTrue); // next Monday
    });

    test('biweekly mid-week start counts from the start week', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.weekly,
        interval: 2,
        weekdayMask: RecurrenceRule.maskFromWeekdays({1}),
        startDate: DateTime(2026, 6, 3), // Wednesday, week 0
      );
      expect(svc.occursOn(rule, DateTime(2026, 6, 8)), isFalse); // week 1
      expect(svc.occursOn(rule, DateTime(2026, 6, 15)), isTrue); // week 2
    });
  });

  group('monthly', () {
    test('same day each month', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.monthly,
        startDate: DateTime(2026, 1, 15),
      );
      expect(svc.occursOn(rule, DateTime(2026, 1, 15)), isTrue);
      expect(svc.occursOn(rule, DateTime(2026, 2, 15)), isTrue);
      expect(svc.occursOn(rule, DateTime(2026, 2, 14)), isFalse);
      expect(svc.occursOn(rule, DateTime(2026, 12, 15)), isTrue);
    });

    test('interval 2 occurs every other month', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.monthly,
        interval: 2,
        startDate: DateTime(2026, 1, 15),
      );
      expect(svc.occursOn(rule, DateTime(2026, 1, 15)), isTrue);
      expect(svc.occursOn(rule, DateTime(2026, 2, 15)), isFalse);
      expect(svc.occursOn(rule, DateTime(2026, 3, 15)), isTrue);
      expect(svc.occursOn(rule, DateTime(2026, 5, 15)), isTrue);
    });

    test('day 31 anchor clamps to the last day of shorter months', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.monthly,
        startDate: DateTime(2026, 1, 31),
      );
      expect(svc.occursOn(rule, DateTime(2026, 1, 31)), isTrue);
      // Feb 2026 has 28 days -> clamps to the 28th.
      expect(svc.occursOn(rule, DateTime(2026, 2, 28)), isTrue);
      expect(svc.occursOn(rule, DateTime(2026, 2, 27)), isFalse);
      // April has 30 days -> clamps to the 30th, not the 31st.
      expect(svc.occursOn(rule, DateTime(2026, 4, 30)), isTrue);
      // March has 31 days -> the original anchor.
      expect(svc.occursOn(rule, DateTime(2026, 3, 31)), isTrue);
    });

    test('clamp lands on Feb 29 in a leap year', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.monthly,
        startDate: DateTime(2024, 1, 31),
      );
      expect(svc.occursOn(rule, DateTime(2024, 2, 29)), isTrue);
      expect(svc.occursOn(rule, DateTime(2024, 2, 28)), isFalse);
    });
  });

  group('occurrencesBetween', () {
    test('is ascending and inclusive of both bounds', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        interval: 2,
        startDate: monday,
      );
      final occ = svc.occurrencesBetween(
        rule,
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 5),
      );
      expect(occ, [
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 3),
        DateTime(2026, 6, 5),
      ]);
    });

    test('clips to the series start', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        startDate: DateTime(2026, 6, 3),
      );
      final occ = svc.occurrencesBetween(
        rule,
        DateTime(2026, 6, 1),
        DateTime(2026, 6, 4),
      );
      expect(occ, [DateTime(2026, 6, 3), DateTime(2026, 6, 4)]);
    });

    test('respects until and returns empty past the end', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        startDate: monday,
        until: DateTime(2026, 6, 5),
      );
      expect(
        svc.occurrencesBetween(rule, DateTime(2026, 6, 4), DateTime(2026, 6, 30)),
        [DateTime(2026, 6, 4), DateTime(2026, 6, 5)],
      );
      expect(
        svc.occurrencesBetween(rule, DateTime(2026, 7, 1), DateTime(2026, 7, 31)),
        isEmpty,
      );
    });

    test('returns empty when the range is entirely before the start', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        startDate: DateTime(2026, 6, 10),
      );
      expect(
        svc.occurrencesBetween(rule, DateTime(2026, 6, 1), DateTime(2026, 6, 5)),
        isEmpty,
      );
    });
  });

  group('nextOccurrenceOnOrAfter', () {
    test('returns the same day when it is an occurrence', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        interval: 2,
        startDate: monday,
      );
      expect(
        svc.nextOccurrenceOnOrAfter(rule, DateTime(2026, 6, 1)),
        DateTime(2026, 6, 1),
      );
    });

    test('skips forward to the next occurrence', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        interval: 2,
        startDate: monday,
      );
      expect(
        svc.nextOccurrenceOnOrAfter(rule, DateTime(2026, 6, 2)),
        DateTime(2026, 6, 3),
      );
    });

    test('jumps to the start when asked before it', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.weekly,
        weekdayMask: RecurrenceRule.maskFromWeekdays({1}),
        startDate: monday,
      );
      expect(
        svc.nextOccurrenceOnOrAfter(rule, DateTime(2026, 5, 1)),
        DateTime(2026, 6, 1),
      );
    });

    test('finds the next monthly occurrence (with clamping)', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.monthly,
        startDate: DateTime(2026, 1, 31),
      );
      expect(
        svc.nextOccurrenceOnOrAfter(rule, DateTime(2026, 2, 1)),
        DateTime(2026, 2, 28),
      );
    });

    test('returns null once the series has ended', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        startDate: monday,
        until: DateTime(2026, 6, 5),
      );
      expect(svc.nextOccurrenceOnOrAfter(rule, DateTime(2026, 6, 6)), isNull);
    });
  });

  group('validate', () {
    test('accepts a well-formed rule', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.weekly,
        weekdayMask: RecurrenceRule.maskFromWeekdays({1, 3}),
        startDate: monday,
      );
      expect(rule.validate(), isNull);
    });

    test('rejects interval below 1', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        interval: 0,
        startDate: monday,
      );
      expect(rule.validate(), isNotNull);
    });

    test('rejects a weekly rule with no weekdays', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.weekly,
        startDate: monday,
      );
      expect(rule.validate(), isNotNull);
    });

    test('rejects an until before the start date', () {
      final rule = RecurrenceRule(
        frequency: PlanFrequency.daily,
        startDate: monday,
        until: DateTime(2026, 5, 1),
      );
      expect(rule.validate(), isNotNull);
    });
  });

  group('weekday mask helpers', () {
    test('round-trips weekdays through a mask', () {
      final mask = RecurrenceRule.maskFromWeekdays({1, 3, 5, 7});
      expect(RecurrenceRule.weekdaysFromMask(mask), {1, 3, 5, 7});
    });

    test('ignores out-of-range weekdays', () {
      final mask = RecurrenceRule.maskFromWeekdays({0, 1, 8, 9});
      expect(RecurrenceRule.weekdaysFromMask(mask), {1});
    });
  });
}
