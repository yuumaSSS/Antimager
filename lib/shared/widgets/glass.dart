import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// A frosted "liquid glass" surface: a backdrop blur, a translucent gradient
/// fill, a bright top-edge highlight, and a soft drop shadow.
///
/// Use for hero surfaces (header cards, panels) where the premium frosted look
/// matters. Blur is moderately expensive, so prefer this for a handful of
/// surfaces rather than every list item.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.borderRadius,
    this.blur = 12,
    this.onTap,
    this.tint,
    this.opaque = false,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final double blur;
  final VoidCallback? onTap;

  /// Optional accent tint blended into the glass fill.
  final Color? tint;

  /// When true, paints a solid theme `surface` base behind the translucent
  /// gradient so text stays legible over busy, high-contrast backdrops (e.g. a
  /// Google Map). Keeps the frosted look but lifts contrast. Default false.
  final bool opaque;

  /// Paints the soft drop shadow that makes the surface float. Set false when an
  /// outer wrapper (e.g. `TiltCard`) owns the shadow, so it isn't clipped.
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(AppSpacing.radius);

    var highlight = Colors.white.withValues(alpha: dark ? 0.16 : 0.55);
    var lowlight = Colors.white.withValues(alpha: dark ? 0.07 : 0.22);

    // Over busy backdrops (e.g. a Google Map) the see-through fill kills text
    // contrast, so paint the gradient over a near-opaque surface base.
    if (opaque) {
      final base = theme.colorScheme.surface.withValues(alpha: dark ? 0.9 : 0.94);
      highlight = Color.alphaBlend(highlight, base);
      lowlight = Color.alphaBlend(lowlight, base);
    }

    Widget content = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                  (tint ?? Colors.white).withValues(alpha: tint != null ? 0.22 : 0),
                  highlight,
                ),
                lowlight,
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: dark ? 0.16 : 0.6),
              width: 1.2,
            ),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    if (onTap != null) {
      content = Stack(
        children: [
          content,
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: radius,
                onTap: onTap,
              ),
            ),
          ),
        ],
      );
    }

    if (!shadow) return content;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.32 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: content,
    );
  }
}

/// Tone of a glass snackbar — drives the leading icon and accent tint.
enum GlassSnackKind { info, success, error }

/// Shows a floating, frosted "liquid glass" snackbar (replaces plain
/// `ScaffoldMessenger.showSnackBar(SnackBar(...))` call sites).
void showGlassSnackBar(
  BuildContext context,
  String message, {
  GlassSnackKind kind = GlassSnackKind.info,
  Duration duration = const Duration(seconds: 3),
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: duration,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.all(AppSpacing.lg),
        content: _GlassSnackContent(message: message, kind: kind),
      ),
    );
}

class _GlassSnackContent extends StatelessWidget {
  const _GlassSnackContent({required this.message, required this.kind});

  final String message;
  final GlassSnackKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppSpacing.radius);

    final (accent, icon) = switch (kind) {
      GlassSnackKind.success => (AppColors.success, Icons.check_circle_rounded),
      GlassSnackKind.error => (AppColors.danger, Icons.error_outline_rounded),
      GlassSnackKind.info => (theme.colorScheme.primary, Icons.info_outline_rounded),
    };

    final highlight = Color.alphaBlend(
      accent.withValues(alpha: 0.18),
      Colors.white.withValues(alpha: dark ? 0.12 : 0.55),
    );
    final lowlight = Colors.white.withValues(alpha: dark ? 0.04 : 0.24);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.34 : 0.14),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [highlight, lowlight],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: dark ? 0.16 : 0.6),
                width: 1.2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Icon(icon, color: accent, size: 22),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A frosted "liquid glass" dialog surface, used by [showConfirmDialog] and any
/// custom modal that wants the same look. Pairs a [title] and [content] body
/// with a trailing row of [actions].
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      child: GlassContainer(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            DefaultTextStyle.merge(
              style: theme.textTheme.bodyMedium ?? const TextStyle(),
              child: content,
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (final action in actions) ...[
                  if (action != actions.first)
                    const SizedBox(width: AppSpacing.sm),
                  action,
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Builds a glass [AppBar]: transparent, with a blurred, translucent
/// `flexibleSpace` so content scrolling underneath is frosted.
AppBar glassAppBar({
  required Widget title,
  List<Widget>? actions,
  Widget? leading,
  PreferredSizeWidget? bottom,
  bool centerTitle = false,
}) {
  return AppBar(
    title: title,
    actions: actions,
    leading: leading,
    bottom: bottom,
    centerTitle: centerTitle,
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    flexibleSpace: const _GlassBar(),
  );
}

/// The frosted strip painted behind a glass app bar (covers the status-bar
/// inset too, since it fills the whole `flexibleSpace`).
class _GlassBar extends StatelessWidget {
  const _GlassBar();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: dark ? 0.14 : 0.55),
                Colors.white.withValues(alpha: dark ? 0.05 : 0.28),
              ],
            ),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: dark ? 0.12 : 0.5),
                width: 0.8,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
