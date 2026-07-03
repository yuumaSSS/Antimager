import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// A playful, slowly-drifting "confetti field" backdrop: flat candy-colored
/// shapes (dots, rings, plusses, sparkles) scattered over warm paper, drifting
/// and spinning gently behind the whole app (installed via
/// `MaterialApp.builder`) — the neo-brutalist counterpart of the old aurora.
///
/// Performance notes: the whole field is drawn by a **single** [CustomPainter]
/// (one layer, no per-frame widget allocation) and its repaint is **throttled**
/// to a fixed [_targetFps] via [_ThrottledProgress]. The *speed* of the drift is
/// set by the loop [_cycle] while the *cost* is set by the repaint rate. The
/// painter is isolated in a [RepaintBoundary], and motion is held still when the
/// OS "reduce motion" setting is on.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  /// One looping cycle drives every shape (each with its own phase), so the
  /// field drifts organically without ever snapping back.
  static const Duration _cycle = Duration(seconds: 24);

  /// Repaint cadence — kept well below 60fps so the always-on backdrop stays
  /// cheap; the slow drift hides the stepping.
  static const int _targetFps = 24;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _cycle,
  );

  late final _ThrottledProgress _progress =
      _ThrottledProgress(_controller, fps: _targetFps);

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return ColoredBox(
      // Slightly deeper than the paper panels so outlined cards pop off it.
      color: dark ? const Color(0xFF1C1927) : const Color(0xFFF6F0E1),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  // Holding the field still (reduce motion) costs nothing — the
                  // painter just renders one frame at t = 0.
                  painter: _ConfettiPainter(
                    shapes: _shapesFor(dark),
                    progress: _progress,
                    animate: !reduceMotion,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }

  /// Candy accents kept faint enough that content stays readable in the gaps
  /// between panels; dark mode dims the same hues.
  List<_ShapeSpec> _shapesFor(bool dark) {
    final a = dark ? 0.14 : 0.26;
    return [
      _ShapeSpec(
        shape: _Shape.ring,
        color: const Color(0xFF7B6CFF),
        opacity: a,
        base: const Alignment(-0.85, -0.8),
        size: 120,
        amplitude: 0.10,
        phase: 0.0,
        spin: 0,
      ),
      _ShapeSpec(
        shape: _Shape.dot,
        color: const Color(0xFFFFC93C),
        opacity: a,
        base: const Alignment(0.9, -0.65),
        size: 72,
        amplitude: 0.14,
        phase: 0.22,
        spin: 0,
      ),
      _ShapeSpec(
        shape: _Shape.plus,
        color: const Color(0xFFFF6B6B),
        opacity: a,
        base: const Alignment(0.75, 0.25),
        size: 64,
        amplitude: 0.12,
        phase: 0.45,
        spin: 1,
      ),
      _ShapeSpec(
        shape: _Shape.sparkle,
        color: const Color(0xFF3ECF7A),
        opacity: a,
        base: const Alignment(-0.8, 0.35),
        size: 76,
        amplitude: 0.13,
        phase: 0.62,
        spin: -1,
      ),
      _ShapeSpec(
        shape: _Shape.dot,
        color: const Color(0xFF4D9DFF),
        opacity: a * 0.9,
        base: const Alignment(-0.25, -0.15),
        size: 44,
        amplitude: 0.16,
        phase: 0.8,
        spin: 0,
      ),
      _ShapeSpec(
        shape: _Shape.ring,
        color: const Color(0xFFFF8A3D),
        opacity: a,
        base: const Alignment(0.55, 0.95),
        size: 88,
        amplitude: 0.11,
        phase: 0.35,
        spin: 0,
      ),
      _ShapeSpec(
        shape: _Shape.sparkle,
        color: const Color(0xFFE579C6),
        opacity: a,
        base: const Alignment(-0.6, 1.0),
        size: 56,
        amplitude: 0.12,
        phase: 0.1,
        spin: 1,
      ),
    ];
  }
}

/// A [ValueNotifier] that mirrors [source] but only fires [fps] times per second,
/// quantising the cycle into buckets derived from the loop duration. This holds
/// the repaint rate constant no matter how fast the cycle is.
class _ThrottledProgress extends ValueNotifier<double> {
  _ThrottledProgress(this._source, {required int fps})
      : _steps = _stepsFor(_source, fps),
        super(_source.value) {
    _source.addListener(_tick);
  }

  final AnimationController _source;

  /// Cycle is quantised into this many buckets so ~[fps] repaints happen per
  /// second of the loop.
  final int _steps;
  int _bucket = -1;

  static int _stepsFor(AnimationController source, int fps) {
    final seconds = (source.duration ?? const Duration(seconds: 1)).inMilliseconds / 1000;
    return math.max(1, (fps * seconds).round());
  }

  void _tick() {
    final b = (_source.value * _steps).floor();
    if (b != _bucket) {
      _bucket = b;
      value = _source.value;
    }
  }

  @override
  void dispose() {
    _source.removeListener(_tick);
    super.dispose();
  }
}

enum _Shape { dot, ring, plus, sparkle }

/// Immutable description of one confetti shape and how it drifts.
class _ShapeSpec {
  const _ShapeSpec({
    required this.shape,
    required this.color,
    required this.opacity,
    required this.base,
    required this.size,
    required this.amplitude,
    required this.phase,
    required this.spin,
  });

  final _Shape shape;
  final Color color;
  final double opacity;
  final Alignment base;
  final double size;

  /// How far (in alignment units) the shape wanders from [base].
  final double amplitude;

  /// Offset into the shared cycle so shapes don't move in lockstep.
  final double phase;

  /// Full rotations per cycle (0 = no spin; sign = direction).
  final double spin;
}

/// Draws every shape in one pass, directly to the canvas — flat fills and
/// strokes, a single layer.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.shapes,
    required this.progress,
    required this.animate,
  }) : super(repaint: animate ? progress : null);

  final List<_ShapeSpec> shapes;
  final ValueListenable<double> progress;
  final bool animate;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animate ? progress.value : 0.0;
    for (final s in shapes) {
      final angle = 2 * math.pi * (t + s.phase);
      // Slightly different x/y frequencies give an organic, non-circular drift.
      final dx = s.amplitude * math.sin(angle);
      final dy = s.amplitude * math.cos(angle * 0.8);

      final center = Offset(
        (s.base.x + dx + 1) / 2 * size.width,
        (s.base.y + dy + 1) / 2 * size.height,
      );
      final paint = Paint()..color = s.color.withValues(alpha: s.opacity);
      final r = s.size / 2;

      canvas.save();
      canvas.translate(center.dx, center.dy);
      if (s.spin != 0) canvas.rotate(2 * math.pi * t * s.spin);

      switch (s.shape) {
        case _Shape.dot:
          canvas.drawCircle(Offset.zero, r, paint);
        case _Shape.ring:
          canvas.drawCircle(
            Offset.zero,
            r,
            paint
              ..style = PaintingStyle.stroke
              ..strokeWidth = s.size * 0.18,
          );
        case _Shape.plus:
          final arm = s.size * 0.30;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: s.size, height: arm),
              Radius.circular(arm / 2),
            ),
            paint,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: arm, height: s.size),
              Radius.circular(arm / 2),
            ),
            paint,
          );
        case _Shape.sparkle:
          // Four-point star: points at the compass tips pinched by near-centre
          // waist points.
          final path = Path();
          final waist = r * 0.28;
          for (var i = 0; i < 4; i++) {
            final tip = i * math.pi / 2;
            final mid = tip + math.pi / 4;
            final tipPoint = Offset(r * math.cos(tip), r * math.sin(tip));
            final waistPoint =
                Offset(waist * math.cos(mid), waist * math.sin(mid));
            if (i == 0) {
              path.moveTo(tipPoint.dx, tipPoint.dy);
            } else {
              path.lineTo(tipPoint.dx, tipPoint.dy);
            }
            path.lineTo(waistPoint.dx, waistPoint.dy);
          }
          path.close();
          canvas.drawPath(path, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.shapes != shapes || old.animate != animate;
}
