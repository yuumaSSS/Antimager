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

/// A sticker "illustration" for the [EmptyState]: an outlined candy disc with a
/// hard offset shadow and a small accent dot peeking out behind it, lifting a
/// plain glyph into something friendlier (PRD §8 — never just an icon on
/// emptiness).
class _IllustratedGlyph extends StatelessWidget {
  const _IllustratedGlyph({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final ink = AppColors.outline(dark);
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 14,
            right: 16,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent,
                border: Border.all(color: ink, width: AppSpacing.line),
              ),
            ),
          ),
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primaryContainer,
              border: Border.all(color: ink, width: AppSpacing.line),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow(dark),
                  offset: const Offset(AppSpacing.depth, AppSpacing.depth),
                ),
              ],
            ),
            child: Icon(icon, size: 40, color: scheme.onPrimaryContainer),
          ),
        ],
      ),
    );
  }
}
