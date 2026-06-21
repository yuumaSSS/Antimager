import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/daily_plan/data/repositories/daily_plan_repository_impl.dart';
import 'package:antimager/features/daily_plan/domain/entities/plan_entry.dart';
import 'package:antimager/features/daily_plan/domain/entities/plan_series.dart';
import 'package:antimager/features/daily_plan/domain/entities/recurrence_rule.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DailyPlanRepositoryImpl repo;

  // 2026-06-01 is a Monday.
  final mon = DateTime(2026, 6, 1);
  final tue = DateTime(2026, 6, 2);
  final wed = DateTime(2026, 6, 3);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DailyPlanRepositoryImpl(db.dailyPlanDao);
  });

  tearDown(() => db.close());

  Future<PlanSeries> addDailyStretch() async {
    final result = await repo.addSeries(PlanSeriesDraft(
      startMinute: 7 * 60,
      title: 'Stretch',
      rule: RecurrenceRule(frequency: PlanFrequency.daily, startDate: mon),
    ));
    return result.valueOrNull!;
  }

  test('recurring occurrences appear in the day list, merged and sorted', () async {
    await addDailyStretch();
    await repo.addEntry(PlanEntryDraft(date: mon, startMinute: 9 * 60, title: 'Lunch'));
    await repo.addEntry(PlanEntryDraft(date: mon, startMinute: 6 * 60, title: 'Wake'));

    final entries = await repo.watchEntriesForDate(mon).first;
    expect(entries.map((e) => e.title), ['Wake', 'Stretch', 'Lunch']);

    final stretch = entries.firstWhere((e) => e.title == 'Stretch');
    expect(stretch.isRecurring, isTrue);
    expect(stretch.id, contains('@2026-06-01'));
  });

  test('occurs only on matching dates for a weekly series', () async {
    await repo.addSeries(PlanSeriesDraft(
      startMinute: 8 * 60,
      title: 'Lecture',
      rule: RecurrenceRule(
        frequency: PlanFrequency.weekly,
        weekdayMask: RecurrenceRule.maskFromWeekdays({1, 3}), // Mon, Wed
        startDate: mon,
      ),
    ));

    expect((await repo.watchEntriesForDate(mon).first).map((e) => e.title),
        ['Lecture']);
    expect(await repo.watchEntriesForDate(tue).first, isEmpty);
    expect((await repo.watchEntriesForDate(wed).first).map((e) => e.title),
        ['Lecture']);
  });

  test('marking an occurrence done only affects that day', () async {
    await addDailyStretch();
    final monId = (await repo.watchEntriesForDate(mon).first).single.id;

    await repo.setDone(monId, true);

    expect((await repo.watchEntriesForDate(mon).first).single.done, isTrue);
    expect((await repo.watchEntriesForDate(tue).first).single.done, isFalse);
  });

  test('deleting an occurrence cancels just that day, series continues', () async {
    await addDailyStretch();
    final monId = (await repo.watchEntriesForDate(mon).first).single.id;

    await repo.deleteEntry(monId);

    expect(await repo.watchEntriesForDate(mon).first, isEmpty);
    expect((await repo.watchEntriesForDate(tue).first).single.title, 'Stretch');
  });

  test('editing an occurrence overrides only that day', () async {
    await addDailyStretch();
    final monEntry = (await repo.watchEntriesForDate(mon).first).single;

    await repo.updateEntry(monEntry.copyWith(title: 'Morning yoga'));

    expect((await repo.watchEntriesForDate(mon).first).single.title,
        'Morning yoga');
    expect((await repo.watchEntriesForDate(tue).first).single.title, 'Stretch');
  });

  test('getEntry reconstructs a recurring occurrence and reflects overrides',
      () async {
    await addDailyStretch();
    final monId = (await repo.watchEntriesForDate(mon).first).single.id;

    final before = await repo.getEntry(monId);
    expect(before.valueOrNull?.title, 'Stretch');
    expect(before.valueOrNull?.isRecurring, isTrue);

    await repo.deleteEntry(monId); // cancel this day
    expect((await repo.getEntry(monId)).isFailure, isTrue);
  });

  test('deleting a series removes its occurrences and overrides', () async {
    final series = await addDailyStretch();
    final monId = (await repo.watchEntriesForDate(mon).first).single.id;
    await repo.setDone(monId, true); // create an override row

    await repo.deleteSeries(series.id);

    expect(await repo.watchEntriesForDate(mon).first, isEmpty);
    expect(await repo.watchEntriesForDate(tue).first, isEmpty);
    expect((await repo.activeSeries()).valueOrNull, isEmpty);
    // The override is gone too: a recreated series with the same date starts
    // fresh (not done).
    expect(await db.dailyPlanDao.overridesForDate(mon), isEmpty);
  });

  test('entriesForDate (one-shot) also merges recurring occurrences', () async {
    await addDailyStretch();
    final result = await repo.entriesForDate(mon);
    expect(result.valueOrNull!.map((e) => e.title), ['Stretch']);
  });

  test('endSeries truncates the series and clears later overrides', () async {
    final series = await addDailyStretch();
    // Override a future day, which should be cleared by the truncation.
    final wedId = (await repo.watchEntriesForDate(wed).first).single.id;
    await repo.setDone(wedId, true);

    // End on Tuesday: Mon/Tue remain, Wed onward gone.
    await repo.endSeries(series.id, tue);

    expect((await repo.watchEntriesForDate(mon).first).single.title, 'Stretch');
    expect((await repo.watchEntriesForDate(tue).first).single.title, 'Stretch');
    expect(await repo.watchEntriesForDate(wed).first, isEmpty);
    expect(await db.dailyPlanDao.overridesForDate(wed), isEmpty);
  });

  test('endSeries before the start deletes the whole series', () async {
    final series = await addDailyStretch();
    await repo.endSeries(series.id, mon.subtract(const Duration(days: 1)));
    expect((await repo.activeSeries()).valueOrNull, isEmpty);
  });

  test('splitSeries ends the original and starts a new one from the date',
      () async {
    final original = await addDailyStretch();

    await repo.splitSeries(
      original: original,
      fromDate: wed,
      newPart: PlanSeriesDraft(
        startMinute: 8 * 60,
        title: 'New routine',
        rule: RecurrenceRule(frequency: PlanFrequency.daily, startDate: wed),
      ),
    );

    // Before the split: original content. From the split: new content.
    expect((await repo.watchEntriesForDate(mon).first).single.title, 'Stretch');
    expect((await repo.watchEntriesForDate(tue).first).single.title, 'Stretch');
    expect((await repo.watchEntriesForDate(wed).first).single.title,
        'New routine');
    expect((await repo.watchEntriesForDate(wed).first).single.startMinute,
        8 * 60);
    // Two series now exist (the truncated original + the new one).
    expect((await repo.activeSeries()).valueOrNull, hasLength(2));
  });

  test('splitSeries at the start edits the whole series in place', () async {
    final original = await addDailyStretch();

    await repo.splitSeries(
      original: original,
      fromDate: mon, // == start
      newPart: PlanSeriesDraft(
        startMinute: 8 * 60,
        title: 'Renamed',
        rule: RecurrenceRule(frequency: PlanFrequency.daily, startDate: mon),
      ),
    );

    expect((await repo.activeSeries()).valueOrNull, hasLength(1));
    expect((await repo.watchEntriesForDate(mon).first).single.title, 'Renamed');
    expect((await repo.watchEntriesForDate(tue).first).single.title, 'Renamed');
  });

  group('recurring reminders', () {
    // Daily series at 08:00 from Monday; reminder window opens at 07:50.
    Future<String> seedAndOccurrenceId() async {
      await repo.addSeries(PlanSeriesDraft(
        startMinute: 8 * 60,
        title: 'Workout',
        rule: RecurrenceRule(frequency: PlanFrequency.daily, startDate: mon),
      ));
      return (await repo.watchEntriesForDate(mon).first).single.id;
    }

    test('is due within the lead window', () async {
      await seedAndOccurrenceId();
      final due = await repo.dueRecurringReminders(DateTime(2026, 6, 1, 7, 55));
      expect(due.valueOrNull!.map((e) => e.title), ['Workout']);
    });

    test('is not due before the window opens', () async {
      await seedAndOccurrenceId();
      final due = await repo.dueRecurringReminders(DateTime(2026, 6, 1, 7, 0));
      expect(due.valueOrNull, isEmpty);
    });

    test('is not due once past the catch-up grace', () async {
      await seedAndOccurrenceId();
      // Window is 07:50..08:50 (10-min lead + 1h grace); 10:00 is too late.
      final due = await repo.dueRecurringReminders(DateTime(2026, 6, 1, 10, 0));
      expect(due.valueOrNull, isEmpty);
    });

    test('fires once: marking it removes it from the due list', () async {
      final id = await seedAndOccurrenceId();
      final now = DateTime(2026, 6, 1, 7, 55);
      expect((await repo.dueRecurringReminders(now)).valueOrNull, hasLength(1));

      await repo.markRecurringReminderFired(id);
      expect((await repo.dueRecurringReminders(now)).valueOrNull, isEmpty);
    });

    test('excludes done and cancelled occurrences', () async {
      final id = await seedAndOccurrenceId();
      final now = DateTime(2026, 6, 1, 7, 55);

      await repo.setDone(id, true);
      expect((await repo.dueRecurringReminders(now)).valueOrNull, isEmpty);

      await repo.setDone(id, false);
      expect((await repo.dueRecurringReminders(now)).valueOrNull, hasLength(1));

      await repo.deleteEntry(id); // cancel this day
      expect((await repo.dueRecurringReminders(now)).valueOrNull, isEmpty);
    });

    test('the next day fires independently after today fired', () async {
      final id = await seedAndOccurrenceId();
      await repo.markRecurringReminderFired(id);

      final tomorrow = await repo.dueRecurringReminders(DateTime(2026, 6, 2, 7, 55));
      expect(tomorrow.valueOrNull, hasLength(1));
    });
  });

  test('does not occur before the series start date', () async {
    await repo.addSeries(PlanSeriesDraft(
      startMinute: 7 * 60,
      title: 'Later',
      rule: RecurrenceRule(frequency: PlanFrequency.daily, startDate: wed),
    ));
    expect(await repo.watchEntriesForDate(mon).first, isEmpty);
    expect((await repo.watchEntriesForDate(wed).first).single.title, 'Later');
  });
}
