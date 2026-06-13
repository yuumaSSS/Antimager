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

  /// Depth of the "3D bottom border" on cards and buttons.
  static const double depth = 4;
}
