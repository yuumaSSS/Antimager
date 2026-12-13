import 'package:flutter/material.dart';

import '../../features/tasks/domain/entities/quadrant.dart';

/// Friendly, all-ages tactile palette (Duolingo-inspired clarity × clean
/// productivity): calm light/dark surfaces paired with warm, purposeful colour
/// accents so the UI feels lively and enjoyable without being childish or loud.
///
/// The public surface (`outline` / `surface` / `background` / `shadow` /
/// `forQuadrant` + named semantic constants) stays backwards-compatible across
/// every feature call site.
class AppColors {
  AppColors._();

  /// Primary text / high-contrast ink per mode — deep charcoal slate in light
  /// mode (warmer than pure black) and crisp off-white in dark mode.
  static const Color ink = Color(0xFF1F2937);
  static const Color inkDark = Color(0xFFF1F5F9);

  /// Card / panel surface per mode. Pure white cards sit on a soft cloud-gray
  /// canvas in light mode; lifted slate-navy cards sit on a deep navy canvas in
  /// dark mode so 3D tactile lips remain visible.
  static const Color paper = Color(0xFFFFFFFF);
  static const Color paperDark = Color(0xFF1C2733);

  /// App canvas behind cards. Soft cool-warm tint in light mode (easy on the
  /// eyes); Duolingo-inspired deep slate-navy in dark mode.
  static const Color canvas = Color(0xFFF5F7FB);
  static const Color canvasDark = Color(0xFF131B24);

  /// Crisp tactile borders per mode.
  static const Color _borderLight = Color(0xFFE0E6F0);
  static const Color _borderDark = Color(0xFF2D3B4B);

  /// Default 3D bottom-lip colour for neutral interactive surfaces.
  static const Color _lipLight = Color(0xFFCDD6E4);
  static const Color _lipDark = Color(0xFF0C1219);

  static Color outline(bool dark) => dark ? _borderDark : _borderLight;
  static Color surface(bool dark) => dark ? paperDark : paper;
  static Color background(bool dark) => dark ? canvasDark : canvas;
  static Color lip(bool dark) => dark ? _lipDark : _lipLight;

  /// Soft ambient shadow used on floating chrome and static surfaces.
  static Color shadow(bool dark) =>
      dark ? const Color(0x4D060A0F) : const Color(0x141F2937);

  /// Computes a rich, slightly deeper 3D bottom-lip shade for a coloured
  /// surface (classic Duolingo tactile depth without muddy gray shadows).
  static Color shadeLip(Color base, {bool dark = false}) {
    final hsl = HSLColor.fromColor(base);
    final drop = dark ? 0.16 : 0.14;
    return hsl
        .withLightness((hsl.lightness - drop).clamp(0.10, 0.85))
        .withSaturation((hsl.saturation + 0.04).clamp(0.0, 1.0))
        .toColor();
  }

  // Brand & gamification accents — vibrant yet balanced for all ages, chosen
  // to stay legible on both white (`paper`) and dark slate (`paperDark`) cards.
  static const Color primary = Color(0xFF4F6AF5); // friendly indigo-blue
  static const Color primaryDark = Color(0xFF5D76F7); // luminous indigo in dark
  static const Color accent = Color(0xFFF59E0B); // warm honey gold (points/stars)
  static const Color streak = Color(0xFFF97316); // energetic flame orange
  static const Color success = Color(0xFF32B854); // fresh leaf green (done/redeem)
  static const Color danger = Color(0xFFEF4444); // crisp coral red
  static const Color overdue = Color(0xFFE53E3E); // clear overdue alert red

  /// Eisenhower quadrant accents — distinct at a glance without neon harshness.
  static const Color quadrantDoFirst = Color(0xFFEF4444); // coral red (urgent+important)
  static const Color quadrantSchedule = Color(0xFF3B82F6); // clear sky blue (important)
  static const Color quadrantDelegate = Color(0xFFF59E0B); // warm amber (urgent)
  static const Color quadrantEliminate = Color(0xFF64748B); // calm cool slate (neither)

  /// Accent tone for a quadrant.
  static Color forQuadrant(Quadrant q) => switch (q) {
        Quadrant.doFirst => quadrantDoFirst,
        Quadrant.schedule => quadrantSchedule,
        Quadrant.delegate => quadrantDelegate,
        Quadrant.eliminate => quadrantEliminate,
      };
}
