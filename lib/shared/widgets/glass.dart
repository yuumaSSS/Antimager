import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// A clean tactile panel: crisp outlined surface with subtle elevation — the
/// app's hero container for summary headers, sheets, and dialogs.
///
/// Kept the "Glass" name (and the [blur]/[opaque] parameters) from earlier
/// designs so existing call sites stay compatible.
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

  /// Optional accent tint blended subtly into the surface fill and border.
  final Color? tint;

  final bool opaque;

  /// Paints the soft shadow. Set false when an outer wrapper owns the shadow
  /// (so a clipping wrapper doesn't crop it).
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(AppSpacing.radius);

    final fill = tint == null
        ? AppColors.surface(dark)
        : Color.alphaBlend(
            tint!.withValues(alpha: dark ? 0.14 : 0.08),
            AppColors.surface(dark),
          );
    final border = tint == null
        ? AppColors.outline(dark)
        : Color.alphaBlend(
            tint!.withValues(alpha: dark ? 0.42 : 0.34),
            AppColors.outline(dark),
          );

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: Border.all(
          color: border,
          width: AppSpacing.line,
        ),
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: AppColors.shadow(dark),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                  spreadRadius: -6,
                ),
              ]
            : null,
      ),
      child: Padding(padding: padding, child: child),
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

    return content;
  }
}

/// Semantic tone of a snackbar — drives both the leading icon and its colour.
enum GlassSnackKind { info, success, error }

OverlayEntry? _activeSnack;

/// Shows a floating toast (replaces plain
/// `ScaffoldMessenger.showSnackBar(SnackBar(...))` call sites).
///
/// Rendered in the **root overlay**, not a Scaffold's snackbar slot, so it is
/// visible above modal bottom sheets and dialogs too — a Scaffold snackbar
/// draws *behind* a full-height sheet, which made form validation errors
/// invisible (Save appeared to silently do nothing).
/// [bottomOffset] raises the toast above bottom chrome the root overlay can't
/// know about — e.g. the shell's floating nav pill, which the default position
/// would otherwise cover.
void showGlassSnackBar(
  BuildContext context,
  String message, {
  GlassSnackKind kind = GlassSnackKind.info,
  Duration duration = const Duration(seconds: 3),
  double bottomOffset = 0,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  _activeSnack?.remove();

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => Positioned(
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      bottom: MediaQuery.of(context).viewInsets.bottom +
          MediaQuery.of(context).viewPadding.bottom +
          bottomOffset +
          AppSpacing.lg,
      // Overlay entries have no Material ancestor of their own.
      child: Material(
        color: Colors.transparent,
        child: _GlassSnackContent(message: message, kind: kind),
      ),
    ),
  );
  _activeSnack = entry;
  overlay.insert(entry);

  Future.delayed(duration, () {
    if (_activeSnack == entry) _activeSnack = null;
    if (entry.mounted) entry.remove();
  });
}

class _GlassSnackContent extends StatelessWidget {
  const _GlassSnackContent({required this.message, required this.kind});

  final String message;
  final GlassSnackKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;

    final (icon, badgeColor) = switch (kind) {
      GlassSnackKind.success => (Icons.check_circle_rounded, AppColors.success),
      GlassSnackKind.error => (Icons.error_rounded, AppColors.danger),
      GlassSnackKind.info => (Icons.info_rounded, AppColors.primaryDark),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow(dark),
            blurRadius: 18,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: badgeColor, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onInverseSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A clean dialog surface, used by [showConfirmDialog] and any custom modal
/// that wants the same look. Pairs a [title] and [content] body with a trailing
/// row of [actions].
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

/// Builds the app's [AppBar]: transparent, backed by a calm surface strip with
/// a crisp bottom hairline so scrolled content tucks under it cleanly.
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

/// The surface strip painted behind the app bar (covers the status-bar inset
/// too, since it fills the whole `flexibleSpace`).
class _GlassBar extends StatelessWidget {
  const _GlassBar();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background(dark).withValues(alpha: 0.94),
        border: Border(
          bottom: BorderSide(
            color: AppColors.outline(dark),
            width: 1,
          ),
        ),
      ),
    );
  }
}
