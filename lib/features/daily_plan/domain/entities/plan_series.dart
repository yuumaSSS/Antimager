import 'plan_location.dart';
import 'recurrence_rule.dart';

/// A recurring daily-plan definition. Immutable, framework-free. Carries the
/// content shown for each occurrence (times/title/note/colour) plus the
/// [RecurrenceRule] that decides which dates it occurs on. Occurrences are
/// computed on read (see `PlanRecurrenceService`); only deviations are stored
/// as overrides.
class PlanSeries {
  const PlanSeries({
    required this.id,
    required this.startMinute,
    this.endMinute,
    required this.title,
    this.note,
    this.colorIndex = 0,
    this.location,
    this.link,
    required this.rule,
    this.active = true,
    required this.createdAt,
  });

  final String id;
  final int startMinute;
  final int? endMinute;
  final String title;
  final String? note;
  final int colorIndex;

  /// Optional place every occurrence of this series happens at; null if unset.
  final PlanLocation? location;

  /// Optional URL shared by every occurrence; null if unset.
  final String? link;
  final RecurrenceRule rule;
  final bool active;
  final DateTime createdAt;

  PlanSeries copyWith({
    int? startMinute,
    int? Function()? endMinute,
    String? title,
    String? Function()? note,
    int? colorIndex,
    PlanLocation? Function()? location,
    String? Function()? link,
    RecurrenceRule? rule,
    bool? active,
  }) {
    return PlanSeries(
      id: id,
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute != null ? endMinute() : this.endMinute,
      title: title ?? this.title,
      note: note != null ? note() : this.note,
      colorIndex: colorIndex ?? this.colorIndex,
      location: location != null ? location() : this.location,
      link: link != null ? link() : this.link,
      rule: rule ?? this.rule,
      active: active ?? this.active,
      createdAt: createdAt,
    );
  }
}

/// Input payload for creating a [PlanSeries] (id/createdAt assigned by the
/// repository).
class PlanSeriesDraft {
  const PlanSeriesDraft({
    required this.startMinute,
    this.endMinute,
    required this.title,
    this.note,
    this.colorIndex = 0,
    this.location,
    this.link,
    required this.rule,
  });

  final int startMinute;
  final int? endMinute;
  final String title;
  final String? note;
  final int colorIndex;
  final PlanLocation? location;
  final String? link;
  final RecurrenceRule rule;
}
