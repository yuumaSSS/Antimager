import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// An encouraging empty state with an illustration glyph and guidance text
/// (PRD §8 — never just "no data").
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Scroll-safe: in short viewports (e.g. landscape) the illustration + text
    // can exceed the available height. Centre when there's room, otherwise let
    // it scroll instead of overflowing (which looked like it "collided" with
    // the nav bar).
    return LayoutBuilder(
      builder: (context, constraints) {
        // When height is unbounded (e.g. placed inside a scroll view) just lay
        // out the content directly — wrapping it in another scroll view with an
        // infinite min-height would throw.
        if (!constraints.hasBoundedHeight) return _buildContent(theme);
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: _buildContent(theme),
          ),
        );
      },
    );
  }

  Widget _buildContent(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _IllustratedGlyph(icon: icon),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.xl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// A soft, layered "illustration" for the [EmptyState]: concentric haloes that
/// fade outward behind a gradient disc, lifting a plain glyph into something
/// friendlier (PRD §8 — never just an icon on emptiness).
class _IllustratedGlyph extends StatelessWidget {
  const _IllustratedGlyph({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _halo(scheme.primary, 140, 0.06),
          _halo(scheme.primary, 108, 0.10),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(
                    Colors.white.withValues(alpha: 0.5),
                    scheme.primaryContainer,
                  ),
                  scheme.primaryContainer,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.22),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(icon, size: 40, color: scheme.primary),
          ),
        ],
      ),
    );
  }

  Widget _halo(Color color, double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: alpha),
        ),
      );
}
