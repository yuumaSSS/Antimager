/// Consistent spacing and radius scale used across the UI — generous whitespace
/// and soft, fully-rounded pills in the Mibu-inspired minimalist layout.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Corner radius for cards and larger surfaces — soft, generous rounding.
  static const double radius = 20;
  static const double radiusSm = 14;
  static const double radiusLg = 28;

  /// Fully-rounded "pill" radius for chips, toggles and tags (stadium shape).
  static const double pill = 999;

  /// Vertical offset of the whisper drop shadow behind floating surfaces
  /// (paired with a blur radius in the widgets — surfaces are near-flat).
  static const double depth = 6;

  /// Hairline border width on panels, cards and inputs.
  static const double line = 1;
}
