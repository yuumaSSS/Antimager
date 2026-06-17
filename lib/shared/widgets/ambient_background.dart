import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// A soft, slowly-drifting "aurora" backdrop, in the spirit of the Google
/// Gemini app: a few large, low-saturation color washes that breathe and drift
/// gently behind the whole app (installed via `MaterialApp.builder`).
///
/// Performance notes: the whole field is drawn by a **single** [CustomPainter]
/// (one layer, no per-frame widget allocation) and its repaint is **throttled**
/// to a fixed [_targetFps] via [_ThrottledProgress]. Crucially, the *speed* of
/// the drift is set by the loop [_cycle] while the *cost* is set by the repaint
/// rate — so the cycle can be made faster (livelier, more premium) without
/// raising the work, which matters because the frosted `BackdropFilter`
/// surfaces above re-blur whenever this layer changes. The painter is isolated
/// in a [RepaintBoundary], and motion is held still when the OS "reduce motion"
/// setting is on.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  /// One looping cycle drives every blob (each with its own phase), so the whole
  /// field drifts organically without ever snapping back. Shorter = faster, more
  /// alive drift; the repaint cost is unaffected (it's gated by [_targetFps]).
  static const Duration _cycle = Duration(seconds: 18);

  /// Repaint cadence for the aurora — kept well below 60fps so the always-on
  /// backdrop re-blur stays cheap. The soft, large gradients hide the stepping.
  static const int _targetFps = 26;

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
    final blobs = _blobsFor(dark);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF12121C), Color(0xFF0A0A10)]
              : const [Color(0xFFEFF1FF), Color(0xFFF7F8FF)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  // Holding the field still (reduce motion) costs nothing — the
                  // painter just renders one frame at t = 0.
                  painter: _AuroraPainter(
                    blobs: blobs,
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

  /// Gemini-flavoured wash: blue → violet → magenta → cyan, kept light. Dark
  /// mode dims the same hues so the glass surfaces still have color to refract.
  List<_BlobSpec> _blobsFor(bool dark) {
    final dim = dark ? 0.72 : 1.0;
    return [
      _BlobSpec(
        color: const Color(0xFF4C8DFF), // blue
        opacity: (dark ? 0.24 : 0.32) * dim,
        base: const Alignment(-0.9, -0.95),
        size: 380,
        amplitude: 0.24,
        phase: 0.0,
      ),
      _BlobSpec(
        color: const Color(0xFF9B8CFF), // violet
        opacity: (dark ? 0.22 : 0.30) * dim,
        base: const Alignment(1.0, -0.6),
        size: 340,
        amplitude: 0.27,
        phase: 0.33,
      ),
      _BlobSpec(
        color: const Color(0xFFE579C6), // magenta/pink
        opacity: (dark ? 0.20 : 0.26) * dim,
        base: const Alignment(0.95, 1.0),
        size: 360,
        amplitude: 0.22,
        phase: 0.6,
      ),
      _BlobSpec(
        color: const Color(0xFF5FD2E8), // cyan
        opacity: (dark ? 0.18 : 0.24) * dim,
        base: const Alignment(-0.85, 1.05),
        size: 320,
        amplitude: 0.29,
        phase: 0.85,
      ),
    ];
  }
}

/// A [ValueNotifier] that mirrors [source] but only fires [fps] times per second,
/// quantising the cycle into buckets derived from the loop duration. This holds
/// the repaint (and backdrop re-blur) rate constant no matter how fast the cycle
/// is, so speeding up the drift never costs more.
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

/// Immutable description of one aurora blob and how it drifts.
class _BlobSpec {
  const _BlobSpec({
    required this.color,
    required this.opacity,
    required this.base,
    required this.size,
    required this.amplitude,
    required this.phase,
  });

  final Color color;
  final double opacity;
  final Alignment base;
  final double size;

  /// How far (in alignment units) the blob wanders from [base].
  final double amplitude;

  /// Offset into the shared cycle so blobs don't move in lockstep.
  final double phase;
}

/// Draws every blob in one pass, directly to the canvas (radial gradients that
/// fade to transparent — cheap fragment fills, a single layer).
class _AuroraPainter extends CustomPainter {
  _AuroraPainter({
    required this.blobs,
    required this.progress,
    required this.animate,
  }) : super(repaint: animate ? progress : null);

  final List<_BlobSpec> blobs;
  final ValueListenable<double> progress;
  final bool animate;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animate ? progress.value : 0.0;
    for (final b in blobs) {
      final angle = 2 * math.pi * (t + b.phase);
      // Slightly different x/y frequencies give an organic, non-circular drift.
      final dx = b.amplitude * math.sin(angle);
      final dy = b.amplitude * math.cos(angle * 0.8);
      final scale = 1 + 0.16 * math.sin(angle + b.phase * 3);

      // Map alignment (-1..1) to a centre point on the canvas.
      final center = Offset(
        (b.base.x + dx + 1) / 2 * size.width,
        (b.base.y + dy + 1) / 2 * size.height,
      );
      final radius = b.size / 2 * scale;
      final rect = Rect.fromCircle(center: center, radius: radius);

      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            b.color.withValues(alpha: b.opacity),
            b.color.withValues(alpha: 0),
          ],
        ).createShader(rect);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.blobs != blobs || old.animate != animate;
}
