import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/entities/recurrence.dart';

/// Presentation-layer metadata for [Recurrence] — keeps the domain enum UI-free
/// (mirrors [QuadrantUi]).
extension RecurrenceUi on Recurrence {
  String label(AppLocalizations l) => switch (this) {
        Recurrence.none => l.recurrenceNone,
        Recurrence.daily => l.recurrenceDaily,
        Recurrence.weekly => l.recurrenceWeekly,
        Recurrence.monthly => l.recurrenceMonthly,
      };

  IconData get icon => switch (this) {
        Recurrence.none => Icons.block_rounded,
        Recurrence.daily => Icons.today_rounded,
        Recurrence.weekly => Icons.view_week_rounded,
        Recurrence.monthly => Icons.calendar_month_rounded,
      };
}
