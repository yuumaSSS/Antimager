import 'package:antimager/features/daily_plan/domain/entities/plan_recurrence.dart';
import 'package:antimager/features/daily_plan/domain/entities/plan_template.dart';
import 'package:antimager/features/daily_plan/domain/services/plan_recurrence_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = PlanRecurrenceService();
  // 2024-01-01 is a Monday — handy anchor for weekday maths.
  final monday = DateTime(2024, 1, 1);

  PlanTemplate template({
    required PlanRecurrence recurrence,
    int intervalDays = 1,
    int weekdayMask = 0,
    DateTime? startDate,
    DateTime? endDate,
    bool active = true,
  }) {
    return PlanTemplate(
      id: 'tpl',
      startMinute: 540,
      title: 'Habit',
      recurrence: recurrence,
      intervalDays: intervalDays,
      weekdayMask: weekdayMask,
      startDate: startDate ?? monday,
      endDate: endDate,
      active: active,
      createdAt: monday,
    );
  }

  group('matches', () {
    test('daily occurs every day on/after the start', () {
      final t = template(recurrence: PlanRecurrence.daily);
      expect(service.matches(t, monday), isTrue);
      expect(service.matches(t, monday.add(const Duration(days: 5))), isTrue);
    });

    test('does not occur before the start date', () {
      final t = template(recurrence: PlanRecurrence.daily);
      expect(
        service.matches(t, monday.subtract(const Duration(days: 1))),
        isFalse,
      );
    });

    test('does not occur after the end date (inclusive)', () {
      final t = template(
        recurrence: PlanRecurrence.daily,
        endDate: monday.add(const Duration(days: 2)),
      );
      expect(service.matches(t, monday.add(const Duration(days: 2))), isTrue);
      expect(service.matches(t, monday.add(const Duration(days: 3))), isFalse);
    });

    test('inactive templates never match', () {
      final t = template(recurrence: PlanRecurrence.daily, active: false);
      expect(service.matches(t, monday), isFalse);
    });

    test('weekly matches only the masked weekdays', () {
      // Mon (bit0) + Wed (bit2) + Fri (bit4) = 0x15.
      final t = template(
        recurrence: PlanRecurrence.weekly,
        weekdayMask: 0x15,
      );
      expect(service.matches(t, monday), isTrue); // Mon
      expect(service.matches(t, monday.add(const Duration(days: 1))), isFalse); // Tue
      expect(service.matches(t, monday.add(const Duration(days: 2))), isTrue); // Wed
      expect(service.matches(t, monday.add(const Duration(days: 4))), isTrue); // Fri
      expect(service.matches(t, monday.add(const Duration(days: 5))), isFalse); // Sat
    });

    test('everyNDays matches at the interval phase from the start', () {
      final t = template(
        recurrence: PlanRecurrence.everyNDays,
        intervalDays: 3,
      );
      expect(service.matches(t, monday), isTrue); // day 0
      expect(service.matches(t, monday.add(const Duration(days: 1))), isFalse);
      expect(service.matches(t, monday.add(const Duration(days: 3))), isTrue);
      expect(service.matches(t, monday.add(const Duration(days: 6))), isTrue);
    });

    test('everyNDays treats an interval < 1 as daily', () {
      final t = template(
        recurrence: PlanRecurrence.everyNDays,
        intervalDays: 0,
      );
      expect(service.matches(t, monday.add(const Duration(days: 1))), isTrue);
    });
  });

  group('occurrences', () {
    test('enumerates every matching day in range, ascending', () {
      final t = template(
        recurrence: PlanRecurrence.weekly,
        weekdayMask: 0x15, // Mon/Wed/Fri
      );
      final days = service.occurrences(
        t,
        monday,
        monday.add(const Duration(days: 6)), // through Sunday
      );
      expect(days, [
        monday, // Mon
        monday.add(const Duration(days: 2)), // Wed
        monday.add(const Duration(days: 4)), // Fri
      ]);
    });

    test('respects start and end bounds within the range', () {
      final t = template(
        recurrence: PlanRecurrence.daily,
        startDate: monday.add(const Duration(days: 1)),
        endDate: monday.add(const Duration(days: 2)),
      );
      final days = service.occurrences(
        t,
        monday,
        monday.add(const Duration(days: 5)),
      );
      expect(days, [
        monday.add(const Duration(days: 1)),
        monday.add(const Duration(days: 2)),
      ]);
    });
  });
}
