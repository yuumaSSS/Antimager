import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/daily_plan/data/repositories/daily_plan_repository_impl.dart';
import 'package:antimager/features/daily_plan/domain/entities/plan_recurrence.dart';
import 'package:antimager/features/daily_plan/domain/entities/plan_template.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DailyPlanRepositoryImpl repo;

  final today = DateTime(2024, 1, 1); // Monday
  DateTime day(int offset) => today.add(Duration(days: offset));

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DailyPlanRepositoryImpl(db.dailyPlanDao);
  });

  tearDown(() => db.close());

  Future<PlanTemplate> seedDaily() async {
    final result = await repo.addTemplate(
      PlanTemplateDraft(
        startMinute: 540,
        title: 'Stretch',
        recurrence: PlanRecurrence.daily,
        startDate: today,
      ),
    );
    return result.valueOrNull!;
  }

  test('materialises one row per matching day, then is idempotent', () async {
    await seedDaily();

    final first = await repo.materializeForRange(today, day(2));
    expect(first.valueOrNull, hasLength(3));

    // Re-running creates nothing new.
    final second = await repo.materializeForRange(today, day(2));
    expect(second.valueOrNull, isEmpty);

    final monday = (await repo.entriesForDate(today)).valueOrNull!;
    expect(monday, hasLength(1));
    expect(monday.single.templateId, isNotNull);
    expect(monday.single.title, 'Stretch');
  });

  test('does not recreate a completed occurrence', () async {
    await seedDaily();
    await repo.materializeForRange(today, today);
    final entry = (await repo.entriesForDate(today)).valueOrNull!.single;

    await repo.setDone(entry.id, true);
    final again = await repo.materializeForRange(today, today);
    expect(again.valueOrNull, isEmpty);

    // The completed row is still the only one for the day.
    final rows = await db.dailyPlanDao.getForDate(today);
    expect(rows, hasLength(1));
    expect(rows.single.done, isTrue);
  });

  test('does not recreate a skipped occurrence', () async {
    await seedDaily();
    await repo.materializeForRange(today, today);
    final entry = (await repo.entriesForDate(today)).valueOrNull!.single;

    await repo.skipEntry(entry.id);
    // Skipped rows are hidden from the day view…
    expect((await repo.entriesForDate(today)).valueOrNull, isEmpty);

    // …and materialisation must not bring the occurrence back.
    final again = await repo.materializeForRange(today, today);
    expect(again.valueOrNull, isEmpty);
    expect((await repo.entriesForDate(today)).valueOrNull, isEmpty);
  });

  test('weekly template only materialises on masked weekdays', () async {
    await repo.addTemplate(
      PlanTemplateDraft(
        startMinute: 540,
        title: 'Gym',
        recurrence: PlanRecurrence.weekly,
        weekdayMask: 0x15, // Mon/Wed/Fri
        startDate: today,
      ),
    );

    final created = await repo.materializeForRange(today, day(6));
    expect(created.valueOrNull, hasLength(3)); // Mon, Wed, Fri

    expect((await repo.entriesForDate(day(1))).valueOrNull, isEmpty); // Tue
    expect((await repo.entriesForDate(day(2))).valueOrNull, hasLength(1)); // Wed
  });

  test('clearing pristine future entries lets them re-materialise', () async {
    final template = await seedDaily();
    await repo.materializeForRange(today, day(2));

    await repo.clearPristineFutureSeriesEntries(template.id, today);
    expect((await repo.entriesForDate(today)).valueOrNull, isEmpty);

    final recreated = await repo.materializeForRange(today, day(2));
    expect(recreated.valueOrNull, hasLength(3));
  });
}
