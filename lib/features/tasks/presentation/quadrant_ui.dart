import 'package:flutter/material.dart';

import '../domain/entities/quadrant.dart';

/// Presentation metadata for the Eisenhower quadrants (labels, icons).
///
/// Lives in the presentation layer so the domain [Quadrant] enum stays free of
/// UI concerns. Colors come from `AppColors.forQuadrant`.
extension QuadrantUi on Quadrant {
  String get label => switch (this) {
        Quadrant.doFirst => 'Do First',
        Quadrant.schedule => 'Schedule',
        Quadrant.delegate => 'Delegate',
        Quadrant.eliminate => 'Eliminate',
      };

  String get subtitle => switch (this) {
        Quadrant.doFirst => 'Important & Urgent',
        Quadrant.schedule => 'Important · Not Urgent',
        Quadrant.delegate => 'Not Important · Urgent',
        Quadrant.eliminate => 'Not Important · Not Urgent',
      };

  IconData get icon => switch (this) {
        Quadrant.doFirst => Icons.local_fire_department_rounded,
        Quadrant.schedule => Icons.event_rounded,
        Quadrant.delegate => Icons.group_rounded,
        Quadrant.eliminate => Icons.delete_sweep_rounded,
      };
}
