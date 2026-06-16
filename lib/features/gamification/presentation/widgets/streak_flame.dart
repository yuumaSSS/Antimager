import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// An animated "flame" that flickers and grows with the streak length
/// (PRD §8 — flame streak animation, Duolingo-style).
///
/// Dependency-free: a single repeating [AnimationController] drives a gentle
/// scale pulse, an opacity flicker, and (for longer streaks) a warm glow. The
/// hotter the streak, the larger and faster the flame. Honours the platform
/// "reduce motion" / "disable animations" setting by rendering a static flame.
class StreakFlame extends StatefulWidget {
  const StreakFlame({super.key, required this.streak, this.size = 18});

  final int streak;
  final double size;

  @override
  State<StreakFlame> createState() => _StreakFlameState();
}

class _StreakFlameState extends State<StreakFlame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 0 (cold) → 1 (very hot), saturating around a 30-day streak.
  double get _intensity => (widget.streak / 30).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final lit = widget.streak > 0;
    final color = lit
        ? Color.lerp(AppColors.streak, const Color(0xFFFF7043), _intensity)!
        : Theme.of(context).colorScheme.onSurfaceVariant;

    // Respect reduce-motion: render a still flame.
    if (!lit || MediaQuery.maybeDisableAnimationsOf(context) == true) {
      return Icon(Icons.local_fire_department_rounded,
          size: widget.size, color: color);
    }

    final glow = 0.25 + 0.55 * _intensity;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value * 2 * math.pi;
        // Faster, larger flicker as the streak grows.
        final amp = 0.05 + 0.06 * _intensity;
        final scale = 1 + amp * math.sin(t) + 0.02 * math.sin(t * 3.3);
        final opacity = 0.85 + 0.15 * (0.5 + 0.5 * math.sin(t * 2.1));
        return Transform.scale(
          scale: scale,
          child: Container(
            decoration: _intensity > 0.25
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: glow * opacity),
                        blurRadius: widget.size * 0.6,
                      ),
                    ],
                  )
                : null,
            child: Icon(
              Icons.local_fire_department_rounded,
              size: widget.size,
              color: color.withValues(alpha: opacity),
            ),
          ),
        );
      },
    );
  }
}
