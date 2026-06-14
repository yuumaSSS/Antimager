import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A soft, slowly-drifting "aurora" backdrop, in the spirit of the Google
/// Gemini app: a few large, low-saturation color washes that breathe and drift
/// gently behind the whole app (installed via `MaterialApp.builder`).
///
/// Deliberately lightweight — no `BackdropFilter`/blur here, just radial
/// gradients that fade to transparent (cheap fragment fills). The animated
/// layer is isolated in a [RepaintBoundary] so it never repaints the app UI
/// above it, and motion is held still when the OS "reduce motion" setting is on.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  // One long, looping cycle drives every blob (each with its own phase), so the
  // whole field drifts organically without ever snapping back.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 34),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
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
                child: reduceMotion
                    ? _BlobField(blobs: blobs, t: 0)
                    : AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) =>
                            _BlobField(blobs: blobs, t: _controller.value),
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
        amplitude: 0.18,
        phase: 0.0,
      ),
      _BlobSpec(
        color: const Color(0xFF9B8CFF), // violet
        opacity: (dark ? 0.22 : 0.30) * dim,
        base: const Alignment(1.0, -0.6),
        size: 340,
        amplitude: 0.20,
        phase: 0.33,
      ),
      _BlobSpec(
        color: const Color(0xFFE579C6), // magenta/pink
        opacity: (dark ? 0.20 : 0.26) * dim,
        base: const Alignment(0.95, 1.0),
        size: 360,
        amplitude: 0.16,
        phase: 0.6,
      ),
      _BlobSpec(
        color: const Color(0xFF5FD2E8), // cyan
        opacity: (dark ? 0.18 : 0.24) * dim,
        base: const Alignment(-0.85, 1.05),
        size: 320,
        amplitude: 0.22,
        phase: 0.85,
      ),
    ];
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

/// Paints every blob for a given cycle position [t] (0..1).
class _BlobField extends StatelessWidget {
  const _BlobField({required this.blobs, required this.t});

  final List<_BlobSpec> blobs;
  final double t;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [for (final b in blobs) _buildBlob(b)],
    );
  }

  Widget _buildBlob(_BlobSpec b) {
    final angle = 2 * math.pi * (t + b.phase);
    // Slightly different x/y frequencies give an organic, non-circular drift.
    final dx = b.amplitude * math.sin(angle);
    final dy = b.amplitude * math.cos(angle * 0.8);
    final scale = 1 + 0.12 * math.sin(angle + b.phase * 3);

    return Align(
      alignment: Alignment(b.base.x + dx, b.base.y + dy),
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: b.size,
          height: b.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                b.color.withValues(alpha: b.opacity),
                b.color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
