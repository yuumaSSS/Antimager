import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The app-wide backdrop: a single flat canvas colour behind every screen
/// (installed via `MaterialApp.builder`). Modern minimalism keeps the ground
/// quiet — no motion, no ornament — so the outlined cards and type carry the
/// design. (Replaced the earlier drifting "confetti field".)
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ColoredBox(
      color: AppColors.background(dark),
      child: child,
    );
  }
}
