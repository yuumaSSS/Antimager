import 'package:flutter/material.dart';

import '../../features/tasks/domain/entities/quadrant.dart';

/// Clean-pastel palette inspired by Duolingo (PRD §8): soft, friendly colors
/// with enough contrast to feel professional, plus per-quadrant accents.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF8F9AFE); // soft periwinkle
  static const Color primaryDark = Color(0xFFAAB2FE);
  static const Color accent = Color(0xFFFFC93C); // warm amber (points/streak)
  static const Color streak = Color(0xFFFF8A3D); // flame orange

  // Semantic
  static const Color success = Color(0xFF58CC8A);
  static const Color danger = Color(0xFFFF6B6B);
  static const Color overdue = Color(0xFFE5484D);

  // Eisenhower quadrant accents (pastel).
  static const Color quadrantDoFirst = Color(0xFFFF7B7B); // important+urgent
  static const Color quadrantSchedule = Color(0xFF5AA9FF); // important
  static const Color quadrantDelegate = Color(0xFFFFB454); // urgent
  static const Color quadrantEliminate = Color(0xFF7E8A99); // neither (darkened for contrast)

  /// Accent color for a quadrant.
  static Color forQuadrant(Quadrant q) => switch (q) {
        Quadrant.doFirst => quadrantDoFirst,
        Quadrant.schedule => quadrantSchedule,
        Quadrant.delegate => quadrantDelegate,
        Quadrant.eliminate => quadrantEliminate,
      };
}
