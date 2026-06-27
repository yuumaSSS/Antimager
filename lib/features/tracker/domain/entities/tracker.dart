import 'tracker_category.dart';

/// A progress tracker: a goal the user advances over time by logging entries,
/// so they never lose sight of where they are (a student's reading progress, a
/// gamer's farming count, …).
class Tracker {
  const Tracker({
    required this.id,
    required this.title,
    this.note,
    required this.category,
    this.unit,
    this.target,
    this.current = 0,
    this.archived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? note;
  final TrackerCategory category;

  /// What is being counted, e.g. "chapters", "ores", "hours". May be null.
  final String? unit;

  /// Goal value; null for an open-ended counter with no finish line.
  final double? target;

  /// Running total accumulated from the logged entries.
  final double current;

  final bool archived;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Whether this tracker counts toward a fixed goal.
  bool get hasTarget => target != null && target! > 0;

  /// Completion ratio in 0..1, or null for an open-ended tracker.
  double? get progress =>
      hasTarget ? (current / target!).clamp(0.0, 1.0) : null;

  /// Whether the goal has been reached (always false when open-ended).
  bool get isComplete => hasTarget && current >= target!;

  /// How much is left to reach the goal (0 when met or open-ended).
  double get remaining => hasTarget ? (target! - current).clamp(0, target!) : 0;

  Tracker copyWith({
    String? title,
    String? Function()? note,
    TrackerCategory? category,
    String? Function()? unit,
    double? Function()? target,
    double? current,
    bool? archived,
    DateTime? updatedAt,
  }) {
    return Tracker(
      id: id,
      title: title ?? this.title,
      note: note != null ? note() : this.note,
      category: category ?? this.category,
      unit: unit != null ? unit() : this.unit,
      target: target != null ? target() : this.target,
      current: current ?? this.current,
      archived: archived ?? this.archived,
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
    this.unit,
    this.target,
    this.initialValue = 0,
  });

  final String title;
  final String? note;
  final TrackerCategory category;
  final String? unit;
  final double? target;

  /// Starting value, for when the user is already partway through.
  final double initialValue;
}
