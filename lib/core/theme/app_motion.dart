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

/// A refined page transition: a gentle slide-up paired with a fade, so pushing a
/// route feels smooth and a touch premium.
///
/// Deliberately **does not scale** the incoming page. These screens carry
/// frosted (`BackdropFilter`) app bars, and animating a *scale* over a blur
/// forces the whole blur to re-rasterize at a changing transform every frame —
/// ruinously expensive on real GPUs (an emulator hides it), which made the
/// open animation drop frames and look "skipped". A translate + fade only
/// re-samples the backdrop (cheap) and reads clearly even if a frame hitches.
/// Applied app-wide via [ThemeData.pageTransitionsTheme]; iOS is left off the
/// map so it keeps the native Cupertino transition (and its edge swipe-back).
class FadeSlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeSlidePageTransitionsBuilder();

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
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
