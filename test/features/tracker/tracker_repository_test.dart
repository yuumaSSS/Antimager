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

  Future<Tracker> create({List<String> items = const []}) async {
    final result = await repo.createTracker(
      TrackerDraft(
        title: 'Read Biology',
        category: TrackerCategory.study,
        itemTitles: items,
      ),
    );
    return (result as Success<Tracker>).value;
  }

  test('creating with initial items seeds the counts', () async {
    final tracker = await create(items: ['Chapter 1', 'Chapter 2', 'Chapter 3']);
    expect(tracker.totalCount, 3);
    expect(tracker.doneCount, 0);
    expect(tracker.progress, 0);
    expect(tracker.isComplete, isFalse);
  });

  test('ticking items advances the done count and progress', () async {
    final tracker = await create(items: ['A', 'B', 'C', 'D']);
    final items = await repo.watchItems(tracker.id).first;

    await repo.setItemDone(items[0].id, true);
    final after = (await repo.getTracker(tracker.id)) as Success<Tracker>;

    expect(after.value.doneCount, 1);
    expect(after.value.progress, closeTo(1 / 4, 0.0001));
    expect(after.value.isComplete, isFalse);
  });

  test('un-ticking rolls the done count back', () async {
    final tracker = await create(items: ['A', 'B']);
    final items = await repo.watchItems(tracker.id).first;
    await repo.setItemDone(items.first.id, true);
    await repo.setItemDone(items.first.id, false);

    final reloaded = (await repo.getTracker(tracker.id)) as Success<Tracker>;
    expect(reloaded.value.doneCount, 0);
  });

  test('adding an item bumps the total', () async {
    final tracker = await create(items: ['A']);
    await repo.addItem(tracker.id, 'B');

    final reloaded = (await repo.getTracker(tracker.id)) as Success<Tracker>;
    expect(reloaded.value.totalCount, 2);
    expect(await repo.watchItems(tracker.id).first, hasLength(2));
  });

  test('deleting an item rolls it out of the counts', () async {
    final tracker = await create(items: ['A', 'B']);
    final items = await repo.watchItems(tracker.id).first;
    await repo.setItemDone(items[0].id, true);
    await repo.deleteItem(items[0].id);

    final reloaded = (await repo.getTracker(tracker.id)) as Success<Tracker>;
    expect(reloaded.value.totalCount, 1);
    expect(reloaded.value.doneCount, 0);
  });

  test('ticking every item marks the tracker complete', () async {
    final tracker = await create(items: ['A', 'B']);
    final items = await repo.watchItems(tracker.id).first;
    for (final item in items) {
      await repo.setItemDone(item.id, true);
    }

    final reloaded = (await repo.getTracker(tracker.id)) as Success<Tracker>;
    expect(reloaded.value.isComplete, isTrue);
    expect(reloaded.value.progress, 1.0);
    expect(reloaded.value.remaining, 0);
  });

  test('deleting a tracker cascade-deletes its items', () async {
    final tracker = await create(items: ['A', 'B']);

    await repo.deleteTracker(tracker.id);

    expect(await repo.watchTrackers().first, isEmpty);
    expect(await repo.watchItems(tracker.id).first, isEmpty);
  });
}
