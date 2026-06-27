import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/tracker/data/repositories/tracker_repository_impl.dart';
import 'package:antimager/features/tracker/domain/entities/tracker.dart';
import 'package:antimager/features/tracker/domain/entities/tracker_category.dart';
import 'package:antimager/core/utils/result.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late TrackerRepositoryImpl repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = TrackerRepositoryImpl(db.trackerDao);
  });

  tearDown(() => db.close());

  Future<Tracker> create() async {
    final result = await repo.createTracker(
      const TrackerDraft(
        title: 'Read Biology',
        category: TrackerCategory.study,
        unit: 'chapters',
        target: 30,
      ),
    );
    return (result as Success<Tracker>).value;
  }

  test('logging progress accumulates the running total', () async {
    final tracker = await create();
    expect(tracker.current, 0);

    await repo.logProgress(tracker.id, 5);
    final after = (await repo.logProgress(tracker.id, 3)) as Success<Tracker>;

    expect(after.value.current, 8);
    expect(after.value.progress, closeTo(8 / 30, 0.0001));
    expect(after.value.isComplete, isFalse);
  });

  test('deleting an entry rolls its amount back out of the total', () async {
    final tracker = await create();
    await repo.logProgress(tracker.id, 10);
    final entries = await repo.watchEntries(tracker.id).first;
    expect(entries, hasLength(1));

    await repo.deleteEntry(entries.first.id);

    final reloaded =
        (await repo.getTracker(tracker.id)) as Success<Tracker>;
    expect(reloaded.value.current, 0);
    expect(await repo.watchEntries(tracker.id).first, isEmpty);
  });

  test('reaching the target marks the tracker complete', () async {
    final tracker = await create();
    final done = (await repo.logProgress(tracker.id, 30)) as Success<Tracker>;
    expect(done.value.isComplete, isTrue);
    expect(done.value.progress, 1.0);
    expect(done.value.remaining, 0);
  });

  test('deleting a tracker cascade-deletes its entries', () async {
    final tracker = await create();
    await repo.logProgress(tracker.id, 4);

    await repo.deleteTracker(tracker.id);

    expect(await repo.watchTrackers().first, isEmpty);
    expect(await repo.watchEntries(tracker.id).first, isEmpty);
  });
}
