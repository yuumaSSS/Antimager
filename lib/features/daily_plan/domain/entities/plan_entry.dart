/// A single time-blocked entry in a day's plan (daily-plan feature).
///
/// Immutable, framework-free. Times are minutes-from-midnight (0..1439) so the
/// domain stays free of Flutter's `TimeOfDay`; the presentation layer formats
/// them as `HH:mm`.
class PlanEntry {
  const PlanEntry({
    required this.id,
    required this.date,
    required this.startMinute,
    this.endMinute,
    required this.title,
    this.note,
    this.done = false,
    this.colorIndex = 0,
    this.reminderFired = false,
    this.templateId,
    this.skipped = false,
    required this.createdAt,
  });

  final String id;

  /// The plan day (date-only).
  final DateTime date;

  /// Start time in minutes from midnight.
  final int startMinute;

  /// Optional end time in minutes from midnight.
  final int? endMinute;

  final String title;
  final String? note;
  final bool done;

  /// Index into the presentation accent palette.
  final int colorIndex;

  /// Whether the 10-minutes-before reminder has already fired.
  final bool reminderFired;

  /// Id of the recurring `PlanTemplate` this row was materialised from, or null
  /// for a manual one-off entry.
  final String? templateId;

  /// Whether this occurrence was skipped ("delete this day only"); hidden in UI.
  final bool skipped;

  /// Whether this entry belongs to a recurring series.
  bool get isRecurring => templateId != null;

  final DateTime createdAt;

  PlanEntry copyWith({
    int? startMinute,
    int? Function()? endMinute,
    String? title,
    String? Function()? note,
    bool? done,
    int? colorIndex,
    bool? reminderFired,
    bool? skipped,
  }) {
    return PlanEntry(
      id: id,
      date: date,
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute != null ? endMinute() : this.endMinute,
      title: title ?? this.title,
      note: note != null ? note() : this.note,
      done: done ?? this.done,
      colorIndex: colorIndex ?? this.colorIndex,
      reminderFired: reminderFired ?? this.reminderFired,
      templateId: templateId,
      skipped: skipped ?? this.skipped,
      createdAt: createdAt,
    );
  }
}

/// Input payload for creating a plan entry (id/createdAt assigned by the repo).
class PlanEntryDraft {
  const PlanEntryDraft({
    required this.date,
    required this.startMinute,
    this.endMinute,
    required this.title,
    this.note,
    this.colorIndex = 0,
  });

  final DateTime date;
  final int startMinute;
  final int? endMinute;
  final String title;
  final String? note;
  final int colorIndex;
}
