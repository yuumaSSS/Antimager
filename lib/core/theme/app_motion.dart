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

/// An instant page transition — no fade, scale or slide. Pushing a route (e.g.
/// the New Task form) shows it immediately, which feels snappier than any
/// motion, especially with the frosted app bars that animation would re-blur.
/// Applied app-wide via [ThemeData.pageTransitionsTheme]; iOS is left off the
/// map so it keeps the native Cupertino transition (and its edge swipe-back).
class NoPageTransitionsBuilder extends PageTransitionsBuilder {
  const NoPageTransitionsBuilder();

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
