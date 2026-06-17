import '../../../../core/database/app_database.dart';
import '../../domain/entities/plan_recurrence.dart';
import '../../domain/entities/plan_template.dart';

/// Translates between Drift rows and the [PlanTemplate] domain entity.
extension PlanTemplateRowMapper on PlanTemplateRow {
  PlanTemplate toDomain() => PlanTemplate(
        id: id,
        startMinute: startMinute,
        endMinute: endMinute,
        title: title,
        note: note,
        colorIndex: colorIndex,
        recurrence: PlanRecurrence.fromIndex(recurrence),
        intervalDays: intervalDays,
        weekdayMask: weekdayMask,
        startDate: startDate,
        endDate: endDate,
        active: active,
        createdAt: createdAt,
      );
}

extension PlanTemplateDomainMapper on PlanTemplate {
  PlanTemplateRow toRow() => PlanTemplateRow(
        id: id,
        startMinute: startMinute,
        endMinute: endMinute,
        title: title,
        note: note,
        colorIndex: colorIndex,
        recurrence: recurrence.index,
        intervalDays: intervalDays,
        weekdayMask: weekdayMask,
        startDate: startDate,
        endDate: endDate,
        active: active,
        createdAt: createdAt,
      );
}
