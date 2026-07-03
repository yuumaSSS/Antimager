import 'package:flutter/material.dart';

import '../../core/theme/app_motion.dart';

/// One-shot entrance for sticker surfaces: the child pops in with a small
/// overshoot (scale) and a quick fade, optionally after [delay] so siblings can
/// stagger. Runs once on mount and then costs nothing; renders instantly when
/// the OS "reduce motion" setting is on.
class PopIn extends StatefulWidget {
  const PopIn({super.key, required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  // The delay is baked into the controller as a leading dead zone (Interval)
  // rather than a Timer, so disposal always cancels it (tests assert no
  // pending timers) and there's no setState-after-dispose window.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.pop + widget.delay,
  )..forward();

  double get _start =>
      widget.delay.inMilliseconds /
      (AppMotion.pop + widget.delay).inMilliseconds;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) return widget.child;

    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _controller,
        curve: Interval(_start, 1, curve: Curves.easeOut),
      ),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.85, end: 1).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(_start, 1, curve: AppMotion.bouncy),
          ),
        ),
        child: widget.child,
      ),
    );
  }
}
