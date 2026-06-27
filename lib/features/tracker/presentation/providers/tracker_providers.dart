import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/tracker_repository_impl.dart';
import '../../domain/entities/tracker.dart';
import '../../domain/entities/tracker_entry.dart';
import '../../domain/repositories/tracker_repository.dart';

/// The tracker repository, wired to the shared database.
final trackerRepositoryProvider = Provider<TrackerRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return TrackerRepositoryImpl(db.trackerDao);
});

/// Active trackers, most recently updated first.
final trackersProvider = StreamProvider<List<Tracker>>((ref) {
  return ref.watch(trackerRepositoryProvider).watchTrackers();
});

/// One tracker's live state, kept in sync as progress is logged.
final trackerProvider = StreamProvider.family<Tracker?, String>((ref, id) {
  return ref.watch(trackerRepositoryProvider).watchTrackers().map(
        (list) => list.where((t) => t.id == id).firstOrNull,
      );
});

/// A tracker's entry log, newest first.
final trackerEntriesProvider =
    StreamProvider.family<List<TrackerEntry>, String>((ref, trackerId) {
  return ref.watch(trackerRepositoryProvider).watchEntries(trackerId);
});
