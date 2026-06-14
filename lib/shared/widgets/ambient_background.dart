import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A soft, colorful gradient backdrop with blurred "liquid" blobs.
///
/// Sits behind the whole app (installed via `MaterialApp.builder`) so that the
/// frosted-glass surfaces above it have rich, shifting color to refract —
/// giving the premium liquid-glass look (theme-aware light/dark).
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF131120), Color(0xFF0B0B11)]
              : const [Color(0xFFEBEDFE), Color(0xFFF5F6FF)],
        ),
      ),
      child: Stack(
        children: [
          _Blob(
            color: AppColors.primary,
            opacity: dark ? 0.32 : 0.42,
            alignment: const Alignment(-1.1, -1.0),
            size: 300,
          ),
          _Blob(
            color: AppColors.accent,
            opacity: dark ? 0.22 : 0.34,
            alignment: const Alignment(1.2, -0.5),
            size: 260,
          ),
          _Blob(
            color: AppColors.success,
            opacity: dark ? 0.20 : 0.30,
            alignment: const Alignment(-0.9, 1.2),
            size: 280,
          ),
          _Blob(
            color: AppColors.streak,
            opacity: dark ? 0.18 : 0.26,
            alignment: const Alignment(1.1, 1.1),
            size: 240,
          ),
          child,
        ],
      ),
    );
  }
}

/// A single radial color pool that fades to transparent at its edges.
class _Blob extends StatelessWidget {
  const _Blob({
    required this.color,
    required this.opacity,
    required this.alignment,
    required this.size,
  });

  final Color color;
  final double opacity;
  final Alignment alignment;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: opacity),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
