import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../domain/entities/quadrant.dart';

/// Presentation metadata for the Eisenhower quadrants.
///
/// Labels/subtitles are localized (take an [AppLocalizations]); the icon is
/// language-independent. Colors come from `AppColors.forQuadrant`.
extension QuadrantUi on Quadrant {
  String label(AppLocalizations l) => switch (this) {
        Quadrant.doFirst => l.quadrantDoFirst,
        Quadrant.schedule => l.quadrantSchedule,
        Quadrant.delegate => l.quadrantDelegate,
        Quadrant.eliminate => l.quadrantEliminate,
      };

  String subtitle(AppLocalizations l) => switch (this) {
        Quadrant.doFirst => l.quadrantDoFirstSub,
        Quadrant.schedule => l.quadrantScheduleSub,
        Quadrant.delegate => l.quadrantDelegateSub,
        Quadrant.eliminate => l.quadrantEliminateSub,
      };

  IconData get icon => switch (this) {
        Quadrant.doFirst => Icons.local_fire_department_rounded,
        Quadrant.schedule => Icons.event_rounded,
        Quadrant.delegate => Icons.group_rounded,
        Quadrant.eliminate => Icons.delete_sweep_rounded,
      };
}
