import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/plan_entry.dart';
import '../../domain/entities/plan_location.dart';

/// Builds a [PlanLocation] from a row's coordinate columns, or null when no
/// latitude was stored.
PlanLocation? planLocationFrom(double? latitude, double? longitude, String? name) {
  if (latitude == null || longitude == null) return null;
  return PlanLocation(latitude: latitude, longitude: longitude, name: name);
}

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
        location: planLocationFrom(latitude, longitude, locationName),
        link: link,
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
        latitude: location?.latitude,
        longitude: location?.longitude,
        locationName: location?.name,
        link: link,
        createdAt: createdAt,
      );

  /// Location columns for an insert/update companion (a one-off entry).
  PlanEntriesCompanion locationValues() => PlanEntriesCompanion(
        latitude: Value(location?.latitude),
        longitude: Value(location?.longitude),
        locationName: Value(location?.name),
      );
}
