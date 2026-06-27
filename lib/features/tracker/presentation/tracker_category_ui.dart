import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/entities/tracker_category.dart';

/// Presentation metadata for tracker categories: a localized label, a
/// language-independent icon, and an accent colour used to tint the card.
extension TrackerCategoryUi on TrackerCategory {
  String label(AppLocalizations l) => switch (this) {
        TrackerCategory.study => l.trackerCategoryStudy,
        TrackerCategory.gaming => l.trackerCategoryGaming,
        TrackerCategory.fitness => l.trackerCategoryFitness,
        TrackerCategory.work => l.trackerCategoryWork,
        TrackerCategory.other => l.trackerCategoryOther,
      };

  IconData get icon => switch (this) {
        TrackerCategory.study => Icons.menu_book_rounded,
        TrackerCategory.gaming => Icons.sports_esports_rounded,
        TrackerCategory.fitness => Icons.fitness_center_rounded,
        TrackerCategory.work => Icons.work_outline_rounded,
        TrackerCategory.other => Icons.track_changes_rounded,
      };

  Color get color => switch (this) {
        TrackerCategory.study => const Color(0xFF5AA9FF),
        TrackerCategory.gaming => const Color(0xFFB57EDC),
        TrackerCategory.fitness => const Color(0xFF58CC8A),
        TrackerCategory.work => const Color(0xFFFFC93C),
        TrackerCategory.other => const Color(0xFF8F9AFE),
      };
}
