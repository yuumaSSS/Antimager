import 'package:flutter/material.dart';

import '../../features/tasks/domain/entities/quadrant.dart';

/// Modern-minimalist monochrome palette: pure black-on-white / white-on-black,
/// hairline borders, soft shadows, no colour. Differentiation comes from
/// typography, spacing and a restrained grayscale ramp — never hue.
///
/// The public surface (outline / surface / shadow / forQuadrant + the named
/// accent constants) is unchanged from the earlier candy palette so existing
/// call sites re-skin automatically.
class AppColors {
  AppColors._();

  /// Strong foreground ink (text, icons, high-contrast marks) per mode. Kept
  /// near-pure black / near-pure white for Mibu's crisp high-contrast type.
  static const Color ink = Color(0xFF0E0E0E);
  static const Color inkDark = Color(0xFFF6F6F6);

  /// Card / panel surface per mode. Light surfaces are pure white — cards sit
  /// on a white canvas and separate by a hairline, not a fill (airy, flat).
  static const Color paper = Color(0xFFFFFFFF);
  static const Color paperDark = Color(0xFF141414);

  /// App canvas behind the cards. Pure white in light mode (Mibu); near-black
  /// (OLED) in dark, with cards lifted a touch above it.
  static const Color canvas = Color(0xFFFFFFFF);
  static const Color canvasDark = Color(0xFF050505);

  /// Hairline border / divider per mode — soft gray, never ink.
  static const Color _borderLight = Color(0xFFEAEAEA);
  static const Color _borderDark = Color(0xFF262626);

  static Color outline(bool dark) => dark ? _borderDark : _borderLight;
  static Color surface(bool dark) => dark ? paperDark : paper;
  static Color background(bool dark) => dark ? canvasDark : canvas;

  /// Whisper-soft shadow tint. Mibu is essentially flat, so surfaces only
  /// barely lift off the canvas (the blur is set in the widgets).
  static Color shadow(bool dark) =>
      dark ? const Color(0x40000000) : const Color(0x0D000000);

  /// The single neutral "accent" — one mid-gray used for decorative tints,
  /// gamified glyphs, chart marks and progress fills. Chosen to read on both a
  /// white and a near-black card, since these constants can't vary by mode.
  static const Color primary = Color(0xFF8A8A8A);
  static const Color primaryDark = Color(0xFF8A8A8A);
  static const Color accent = Color(0xFF8A8A8A);
  static const Color streak = Color(0xFF8A8A8A);
  static const Color success = Color(0xFF8A8A8A);
  static const Color danger = Color(0xFF6E6E6E);
  static const Color overdue = Color(0xFF6E6E6E);

  /// Eisenhower quadrant tones — a monochrome ramp from strongest (Do First)
  /// to faintest (Eliminate), so the matrix still reads as a group. Kept in the
  /// mid-gray band so every tone stays legible on both a white and a dark card.
  static const Color quadrantDoFirst = Color(0xFF666666);
  static const Color quadrantSchedule = Color(0xFF808080);
  static const Color quadrantDelegate = Color(0xFF9A9A9A);
  static const Color quadrantEliminate = Color(0xFFB0B0B0);

  /// Accent tone for a quadrant.
  static Color forQuadrant(Quadrant q) => switch (q) {
        Quadrant.doFirst => quadrantDoFirst,
        Quadrant.schedule => quadrantSchedule,
        Quadrant.delegate => quadrantDelegate,
        Quadrant.eliminate => quadrantEliminate,
      };
}
