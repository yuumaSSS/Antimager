import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/daily_plan/data/repositories/daily_plan_repository_impl.dart';
import 'package:antimager/features/daily_plan/domain/entities/plan_entry.dart';
import 'package:antimager/features/daily_plan/domain/entities/plan_location.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DailyPlanRepositoryImpl repo;
  final day = DateTime(2026, 6, 16);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DailyPlanRepositoryImpl(db.dailyPlanDao);
  });

  tearDown(() => db.close());

  test('adds entries and returns them ordered by start time', () async {
    await repo.addEntry(PlanEntryDraft(
        date: day, startMinute: 600, title: 'Lunch'));
    await repo.addEntry(PlanEntryDraft(
        date: day, startMinute: 540, endMinute: 600, title: 'Deep work'));

    final entries = await repo.watchEntriesForDate(day).first;
    expect(entries.map((e) => e.title), ['Deep work', 'Lunch']);
    expect(entries.first.endMinute, 600);
  });

  test('only returns entries for the given day', () async {
    await repo.addEntry(PlanEntryDraft(
        date: day, startMinute: 540, title: 'Today'));
    await repo.addEntry(PlanEntryDraft(
        date: day.add(const Duration(days: 1)),
        startMinute: 540,
        title: 'Tomorrow'));

    final entries = await repo.watchEntriesForDate(day).first;
    expect(entries.map((e) => e.title), ['Today']);
  });

  test('rejects an end time that is not after the start', () async {
    final result = await repo.addEntry(PlanEntryDraft(
        date: day, startMinute: 600, endMinute: 600, title: 'Bad'));
    expect(result.isFailure, isTrue);
    expect(await repo.watchEntriesForDate(day).first, isEmpty);
  });

  test('persists a location and clears it on update', () async {
    final created = await repo.addEntry(PlanEntryDraft(
      date: day,
      startMinute: 540,
      title: 'Standup',
      location: const PlanLocation(
          latitude: -6.2, longitude: 106.8, name: 'Office'),
    ));
    final entry = created.valueOrNull!;
    expect(entry.location?.name, 'Office');
    expect(entry.location?.latitude, -6.2);

    // Reload from storage to confirm it round-trips through the columns.
    final loaded = (await repo.watchEntriesForDate(day).first).single;
    expect(loaded.location?.longitude, 106.8);

    // Updating with a null location clears it.
    await repo.updateEntry(loaded.copyWith(location: () => null));
    final cleared = (await repo.watchEntriesForDate(day).first).single;
    expect(cleared.location, isNull);
  });

  test('toggles done and deletes', () async {
    final created = await repo.addEntry(PlanEntryDraft(
        date: day, startMinute: 540, title: 'Task'));
    final id = created.valueOrNull!.id;

    await repo.setDone(id, true);
    expect((await repo.watchEntriesForDate(day).first).single.done, isTrue);

    await repo.deleteEntry(id);
    expect(await repo.watchEntriesForDate(day).first, isEmpty);
  });
}
