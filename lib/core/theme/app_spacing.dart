/// Consistent spacing and radius scale used across the UI (PRD §8 — generous,
/// readable layout).
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Corner radius for cards and buttons (Duolingo-style rounded).
  static const double radius = 16;
  static const double radiusSm = 12;
  static const double radiusLg = 24;

  /// Offset of the hard "sticker" shadow behind cards and buttons — also the
  /// distance a pressed surface travels into its shadow.
  static const double depth = 4;

  /// Ink outline width on panels, cards and buttons (neo-brutalist).
  static const double line = 2;
}
