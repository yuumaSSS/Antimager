import 'package:flutter/material.dart';

/// Centralized motion tokens so animations stay consistent and light across the
/// app (PRD §8). Durations are short and curves gentle — the app should feel
/// quick and responsive, never flashy or sluggish.
class AppMotion {
  AppMotion._();

  /// Button / card press feedback.
  static const Duration fast = Duration(milliseconds: 120);

  /// Generic implicit animations (fades, reveals).
  static const Duration medium = Duration(milliseconds: 240);

  /// Route push/pop transition. A touch longer than a generic fade so the
  /// pushed screen's (sometimes heavy) first build has room to settle inside
  /// the animation window — otherwise a first-frame hitch makes the motion
  /// read as "skipped" on real hardware.
  static const Duration page = Duration(milliseconds: 320);

  /// One-shot task-completion celebration.
  static const Duration celebrate = Duration(milliseconds: 1100);

  /// Sticker pop-in entrance (see `PopIn`).
  static const Duration pop = Duration(milliseconds: 380);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve standard = Curves.easeOut;

  /// Small overshoot for playful entrances — settles quickly, never wobbles.
  static const Curve bouncy = Curves.easeOutBack;
}

/// A pure cross-fade page transition — the most stable motion on real
/// hardware.
///
/// Deliberately has **no spatial movement at all** (no scale, no slide): any
/// transform animated over these heavy first builds re-rasterizes every frame,
/// and a single dropped frame in a translate/scale reads as a visible jump —
/// which made the previous fade+slide look "skipped" on device. Opacity is the
/// one property where a hitched frame is imperceptible, so the push always
/// reads smooth. Applied app-wide via [ThemeData.pageTransitionsTheme]; iOS is
/// left off the map so it keeps the native Cupertino transition (and its edge
/// swipe-back).
class FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadePageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.page;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: AppMotion.standard,
        reverseCurve: AppMotion.standard.flipped,
      ),
      child: child,
    );
  }
}
