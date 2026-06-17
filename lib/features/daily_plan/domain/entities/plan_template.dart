import 'plan_recurrence.dart';

/// A recurring daily-plan definition ("habit"). Immutable and framework-free;
/// times are minutes-from-midnight and dates are date-only, mirroring
/// `PlanEntry`. The schedule is [recurrence] plus its supporting fields, bounded
/// by [startDate]..[endDate].
class PlanTemplate {
  const PlanTemplate({
    required this.id,
    required this.startMinute,
    this.endMinute,
    required this.title,
    this.note,
    this.colorIndex = 0,
    required this.recurrence,
    this.intervalDays = 1,
    this.weekdayMask = 0,
    required this.startDate,
    this.endDate,
    this.active = true,
    required this.createdAt,
  });

  final String id;
  final int startMinute;
  final int? endMinute;
  final String title;
  final String? note;
  final int colorIndex;

  final PlanRecurrence recurrence;

  /// Period for [PlanRecurrence.everyNDays] (>= 1).
  final int intervalDays;

  /// Bitmask of weekdays for [PlanRecurrence.weekly]: bit `i` set means weekday
  /// `i + 1` (Mon = bit 0 … Sun = bit 6).
  final int weekdayMask;

  /// First day the series can appear (date-only); also the [everyNDays] phase.
  final DateTime startDate;

  /// Optional inclusive last day (date-only); null repeats forever.
  final DateTime? endDate;

  final bool active;
  final DateTime createdAt;

  PlanTemplate copyWith({
    int? startMinute,
    int? Function()? endMinute,
    String? title,
    String? Function()? note,
    int? colorIndex,
    PlanRecurrence? recurrence,
    int? intervalDays,
    int? weekdayMask,
    DateTime? startDate,
    DateTime? Function()? endDate,
    bool? active,
  }) {
    return PlanTemplate(
      id: id,
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute != null ? endMinute() : this.endMinute,
      title: title ?? this.title,
      note: note != null ? note() : this.note,
      colorIndex: colorIndex ?? this.colorIndex,
      recurrence: recurrence ?? this.recurrence,
      intervalDays: intervalDays ?? this.intervalDays,
      weekdayMask: weekdayMask ?? this.weekdayMask,
      startDate: startDate ?? this.startDate,
      endDate: endDate != null ? endDate() : this.endDate,
      active: active ?? this.active,
      createdAt: createdAt,
    );
  }
}

/// Input payload for creating a plan template (id/createdAt assigned by the
/// repository).
class PlanTemplateDraft {
  const PlanTemplateDraft({
    required this.startMinute,
    this.endMinute,
    required this.title,
    this.note,
    this.colorIndex = 0,
    required this.recurrence,
    this.intervalDays = 1,
    this.weekdayMask = 0,
    required this.startDate,
    this.endDate,
  });

  final int startMinute;
  final int? endMinute;
  final String title;
  final String? note;
  final int colorIndex;
  final PlanRecurrence recurrence;
  final int intervalDays;
  final int weekdayMask;
  final DateTime startDate;
  final DateTime? endDate;
}
