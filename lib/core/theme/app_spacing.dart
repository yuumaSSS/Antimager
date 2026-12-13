/// Consistent spacing, radius, and tactile depth tokens across the UI.
///
/// Combines clean, generous whitespace with Duolingo-inspired tactile surfaces:
/// structured rounded corners, crisp `1.5px` outlines, and restrained 3D bottom
/// lips (`4px` on CTA buttons, `3px` on interactive cards).
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Corner radius for cards and larger surfaces — warm, structured rounding.
  static const double radius = 18;
  static const double radiusSm = 14;
  static const double radiusLg = 24;

  /// Fully-rounded "pill" radius for chips, badges and floating nav chrome.
  static const double pill = 999;

  /// Vertical thickness of the 3D tactile bottom lip on primary buttons.
  static const double depth = 4;

  /// Subtle 3D tactile bottom lip on interactive cards.
  static const double cardDepth = 3;

  /// Crisp tactile border width on cards, panels and inputs.
  static const double line = 1.5;
}
