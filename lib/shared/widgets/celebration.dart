import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';

/// A celebration request. [id] is a monotonically increasing sequence so the
/// overlay can tell a fresh trigger from a rebuild with the same value.
class Celebration {
  const Celebration({required this.id, required this.points});

  final int id;
  final int points;
}

/// Fires task-completion celebrations from anywhere (use cases / screens) to the
/// single app-wide [CelebrationOverlay]. Decoupled via Riverpod so callers don't
/// need a [BuildContext] near the overlay (PRD §8 — confetti / points fly-up).
class CelebrationController extends Notifier<Celebration?> {
  int _seq = 0;

  @override
  Celebration? build() => null;

  /// Plays a burst; pass the [points] earned to show a "+N" fly-up. Also fires
  /// a short haptic + system sound so completion feels rewarding (PRD §8 —
  /// celebration sound; kept dependency-free via platform feedback).
  void celebrate({int points = 0}) {
    _seq++;
    state = Celebration(id: _seq, points: points);
    _playFeedback();
  }

  void _playFeedback() {
    // Best-effort: platform feedback must never throw into business logic.
    try {
      HapticFeedback.mediumImpact();
      SystemSound.play(SystemSoundType.alert);
    } catch (_) {}
  }
}

final celebrationProvider =
    NotifierProvider<CelebrationController, Celebration?>(
  CelebrationController.new,
);

/// App-wide overlay that plays a lightweight, dependency-free celebration:
/// a confetti burst, a checkmark pop, and a "+N" points fly-up. Installed once
/// near the app root; idle cost is a single [IgnorePointer]+[Stack] with no
/// painting until a [Celebration] arrives.
class CelebrationOverlay extends ConsumerStatefulWidget {
  const CelebrationOverlay({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends ConsumerState<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final _rng = math.Random();
  List<_Confetto> _confetti = const [];
  int _points = 0;
  int _lastId = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.celebrate,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _play(Celebration event) {
    _points = event.points;
    _confetti = _generate();
    _controller.forward(from: 0);
  }

  List<_Confetto> _generate() {
    const palette = [
      AppColors.primary,
      AppColors.accent,
      AppColors.success,
      AppColors.streak,
      AppColors.quadrantSchedule,
      AppColors.quadrantDoFirst,
    ];
    return List.generate(22, (_) {
      // Launch upward-ish from just above centre, fanning left and right.
      final angle = -math.pi / 2 + (_rng.nextDouble() - 0.5) * 2.4;
      return _Confetto(
        angle: angle,
        speed: 0.45 + _rng.nextDouble() * 0.5,
        color: palette[_rng.nextInt(palette.length)],
        size: 7 + _rng.nextDouble() * 7,
        rotation: _rng.nextDouble() * math.pi,
        rotationSpeed: (_rng.nextDouble() - 0.5) * 12,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Celebration?>(celebrationProvider, (previous, next) {
      if (next != null && next.id != _lastId) {
        _lastId = next.id;
        _play(next);
      }
    });

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                if (!_controller.isAnimating) {
                  return const SizedBox.shrink();
                }
                return _CelebrationLayer(
                  t: _controller.value,
                  confetti: _confetti,
                  points: _points,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Paints the confetti and overlays the checkmark + points fly-up for a single
/// frame at progress [t] (0..1).
class _CelebrationLayer extends StatelessWidget {
  const _CelebrationLayer({
    required this.t,
    required this.confetti,
    required this.points,
  });

  final double t;
  final List<_Confetto> confetti;
  final int points;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Checkmark pops in over the first ~40% then holds; points rise and fade.
    final pop = Curves.easeOutBack.transform(math.min(1.0, t / 0.4));
    final fade = (1 - math.max(0.0, (t - 0.7) / 0.3)).clamp(0.0, 1.0).toDouble();
    final rise = 40.0 * Curves.easeOut.transform(t);

    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _ConfettiPainter(confetti, t)),
        ),
        Opacity(
          opacity: fade,
          child: Transform.scale(
            scale: pop,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadeLip(AppColors.success),
                    offset: const Offset(0, 4),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 44,
              ),
            ),
          ),
        ),
        if (points > 0)
          Transform.translate(
            offset: Offset(0, -68 - rise),
            child: Opacity(
              opacity: fade,
              child: Text(
                '+$points',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.accent,
                  shadows: [
                    Shadow(
                      color: scheme.shadow.withValues(alpha: 0.25),
                      offset: const Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A single confetti piece. Position is derived from [t] in the painter.
class _Confetto {
  const _Confetto({
    required this.angle,
    required this.speed,
    required this.color,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
  });

  final double angle;
  final double speed;
  final Color color;
  final double size;
  final double rotation;
  final double rotationSpeed;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.confetti, this.t);

  final List<_Confetto> confetti;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height * 0.42);
    final reach = size.shortestSide;
    final opacity = (1 - t).clamp(0.0, 1.0);
    for (final c in confetti) {
      final dx = math.cos(c.angle) * c.speed * reach * t;
      // Initial upward launch, then gravity pulls down over time.
      final dy = math.sin(c.angle) * c.speed * reach * t +
          1.6 * reach * t * t;
      final paint = Paint()..color = c.color.withValues(alpha: opacity);
      canvas
        ..save()
        ..translate(origin.dx + dx, origin.dy + dy)
        ..rotate(c.rotation + c.rotationSpeed * t);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: c.size,
          height: c.size * 0.55,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
