import 'plan_location.dart';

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
    this.location,
    this.link,
    this.seriesId,
    this.occurrenceDate,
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

  /// Optional place where this block happens; null when no location was set.
  final PlanLocation? location;

  /// Optional URL attached to this block (meeting link, doc, ticket…);
  /// double-tapping the plan card opens it.
  final String? link;

  /// Non-null when this entry is a computed occurrence of a recurring
  /// [PlanSeries] (its [id] is then a synthetic `OccurrenceRef` id); null for an
  /// ordinary one-off entry stored in `PlanEntries`.
  final String? seriesId;

  /// The occurrence date for a recurring entry (date-only); null for one-offs.
  final DateTime? occurrenceDate;

  /// Whether this entry comes from a recurring series.
  bool get isRecurring => seriesId != null;

  final DateTime createdAt;

  PlanEntry copyWith({
    int? startMinute,
    int? Function()? endMinute,
    String? title,
    String? Function()? note,
    bool? done,
    int? colorIndex,
    bool? reminderFired,
    PlanLocation? Function()? location,
    String? Function()? link,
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
      location: location != null ? location() : this.location,
      link: link != null ? link() : this.link,
      seriesId: seriesId,
      occurrenceDate: occurrenceDate,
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
    this.location,
    this.link,
  });

  final DateTime date;
  final int startMinute;
  final int? endMinute;
  final String title;
  final String? note;
  final int colorIndex;
  final PlanLocation? location;
  final String? link;
}
