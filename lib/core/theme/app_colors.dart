import 'package:flutter/material.dart';

import '../../features/tasks/domain/entities/quadrant.dart';

/// Playful neo-brutalist palette (PRD §8): bright candy accents on warm paper,
/// everything outlined in ink with hard offset shadows — bold, fun, sticker-like.
class AppColors {
  AppColors._();

  /// Outline + hard-shadow color in light mode (near-black warm ink).
  static const Color ink = Color(0xFF211D19);

  /// Outline color in dark mode (warm off-white, so panels still read as
  /// outlined stickers on the dark backdrop).
  static const Color inkDark = Color(0xFFF2EDE2);

  /// Default panel fill (warm paper) per brightness.
  static const Color paper = Color(0xFFFFFDF4);
  static const Color paperDark = Color(0xFF2A2634);

  static Color outline(bool dark) => dark ? inkDark : ink;
  static Color surface(bool dark) => dark ? paperDark : paper;

  /// Hard offset-shadow color. Solid ink in light mode; in dark mode a plain
  /// black block so it still separates the panel from the dark backdrop.
  static Color shadow(bool dark) => dark ? Colors.black : ink;

  // Brand
  static const Color primary = Color(0xFF7B6CFF); // electric periwinkle
  static const Color primaryDark = Color(0xFF9C90FF);
  static const Color accent = Color(0xFFFFC93C); // sticker yellow (points/streak)
  static const Color streak = Color(0xFFFF8A3D); // flame orange

  // Semantic
  static const Color success = Color(0xFF3ECF7A);
  static const Color danger = Color(0xFFFF5D5D);
  static const Color overdue = Color(0xFFE5484D);

  // Eisenhower quadrant accents (candy-bright).
  static const Color quadrantDoFirst = Color(0xFFFF6B6B); // important+urgent
  static const Color quadrantSchedule = Color(0xFF4D9DFF); // important
  static const Color quadrantDelegate = Color(0xFFFFAF3B); // urgent
  static const Color quadrantEliminate = Color(0xFF8E97A8); // neither

  /// Accent color for a quadrant.
  static Color forQuadrant(Quadrant q) => switch (q) {
        Quadrant.doFirst => quadrantDoFirst,
        Quadrant.schedule => quadrantSchedule,
        Quadrant.delegate => quadrantDelegate,
        Quadrant.eliminate => quadrantEliminate,
      };
}
