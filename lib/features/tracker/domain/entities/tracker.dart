import 'tracker_category.dart';

/// A progress tracker: a goal broken into a checklist of milestone items the
/// user ticks off one by one (a student's chapters, a project's steps, …).
/// Progress is the share of items done — it never goes backward by surprise.
///
/// [doneCount] / [totalCount] are denormalised onto the tracker (kept in sync
/// with the item rows by the DAO) so a list of trackers renders without loading
/// every item.
class Tracker {
  const Tracker({
    required this.id,
    required this.title,
    this.note,
    required this.category,
    this.archived = false,
    this.doneCount = 0,
    this.totalCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? note;
  final TrackerCategory category;
  final bool archived;

  /// How many checklist items are ticked off.
  final int doneCount;

  /// How many checklist items the tracker has in total.
  final int totalCount;

  final DateTime createdAt;
  final DateTime updatedAt;

  /// Whether the tracker has any items yet.
  bool get hasItems => totalCount > 0;

  /// Completion ratio in 0..1, or null when there are no items to measure.
  double? get progress =>
      hasItems ? (doneCount / totalCount).clamp(0.0, 1.0) : null;

  /// Whether every item is ticked (always false when empty).
  bool get isComplete => hasItems && doneCount >= totalCount;

  /// How many items are left to tick (0 when complete or empty).
  int get remaining =>
      hasItems ? (totalCount - doneCount).clamp(0, totalCount) : 0;

  Tracker copyWith({
    String? title,
    String? Function()? note,
    TrackerCategory? category,
    bool? archived,
    int? doneCount,
    int? totalCount,
    DateTime? updatedAt,
  }) {
    return Tracker(
      id: id,
      title: title ?? this.title,
      note: note != null ? note() : this.note,
      category: category ?? this.category,
      archived: archived ?? this.archived,
      doneCount: doneCount ?? this.doneCount,
      totalCount: totalCount ?? this.totalCount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// The fields needed to create a new tracker; the rest are filled in on insert.
class TrackerDraft {
  const TrackerDraft({
    required this.title,
    this.note,
    this.category = TrackerCategory.other,
    this.itemTitles = const [],
  });

  final String title;
  final String? note;
  final TrackerCategory category;

  /// The initial checklist items to create alongside the tracker, in order.
  final List<String> itemTitles;
}
