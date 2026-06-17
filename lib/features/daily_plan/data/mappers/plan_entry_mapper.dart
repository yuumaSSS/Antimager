import '../../../../core/database/app_database.dart';
import '../../domain/entities/plan_entry.dart';

/// Translates between Drift rows and the [PlanEntry] domain entity.
extension PlanEntryRowMapper on PlanEntryRow {
  PlanEntry toDomain() => PlanEntry(
        id: id,
        date: date,
        startMinute: startMinute,
        endMinute: endMinute,
        title: title,
        note: note,
        done: done,
        colorIndex: colorIndex,
        reminderFired: reminderFired,
        templateId: templateId,
        skipped: skipped,
        createdAt: createdAt,
      );
}

extension PlanEntryDomainMapper on PlanEntry {
  PlanEntryRow toRow() => PlanEntryRow(
        id: id,
        date: date,
        startMinute: startMinute,
        endMinute: endMinute,
        title: title,
        note: note,
        done: done,
        colorIndex: colorIndex,
        reminderFired: reminderFired,
        templateId: templateId,
        skipped: skipped,
        createdAt: createdAt,
      );
}
