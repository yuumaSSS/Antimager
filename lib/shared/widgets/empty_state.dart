import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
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

/// A restrained "illustration" for the [EmptyState]: a single outlined disc
/// with a soft shadow and the glyph centred — minimal, never just a bare icon
/// on emptiness.
class _IllustratedGlyph extends StatelessWidget {
  const _IllustratedGlyph({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    return SizedBox(
      width: 120,
      height: 120,
      child: Center(
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.surfaceContainerHigh,
            border: Border.all(
              color: AppColors.outline(dark),
              width: AppSpacing.line,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow(dark),
                blurRadius: 18,
                offset: const Offset(0, 8),
                spreadRadius: -8,
              ),
            ],
          ),
          child: Icon(icon, size: 40, color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
