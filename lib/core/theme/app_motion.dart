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

  /// Route push/pop transition.
  static const Duration page = Duration(milliseconds: 260);

  /// One-shot task-completion celebration.
  static const Duration celebrate = Duration(milliseconds: 1100);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve standard = Curves.easeOut;
}

/// A refined page transition: a quick fade paired with a subtle scale-up
/// (0.98→1.0), so pushing a route feels smooth and a touch premium without the
/// heavier slide that would noticeably re-blur the frosted app bars. Applied
/// app-wide via [ThemeData.pageTransitionsTheme]; iOS is left off the map so it
/// keeps the native Cupertino transition (and its edge swipe-back).
class FadeScalePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeScalePageTransitionsBuilder();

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
    final curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.emphasized,
      reverseCurve: AppMotion.emphasized.flipped,
    );
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.98, end: 1.0).animate(curved),
        child: child,
      ),
    );
  }
}
