import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// Liquid-glass styled date & time pickers (PRD §8 frosted aesthetic).
///
/// These are thin wrappers over the Material [showDatePicker] / [showTimePicker]
/// that (a) frost the whole modal — a full-screen backdrop blur behind a dimmed
/// scrim — and (b) re-theme the picker surface to a translucent frosted panel
/// with a bright hairline border and the brand-primary selection colours, so
/// the calendar matches the rest of the app's glass surfaces.

Future<DateTime?> showGlassDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    builder: (context, child) => _GlassPickerShell(child: child),
  );
}

Future<TimeOfDay?> showGlassTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
}) {
  return showTimePicker(
    context: context,
    initialTime: initialTime,
    builder: (context, child) => _GlassPickerShell(child: child),
  );
}

/// Wraps a picker dialog in a full-screen frosted backdrop and applies the
/// glass picker theme.
class _GlassPickerShell extends StatelessWidget {
  const _GlassPickerShell({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Theme(
      data: _glassPickerTheme(context),
      child: Stack(
        children: [
          // Frost everything behind the modal. IgnorePointer so taps on the
          // empty area still fall through to the barrier (tap-to-dismiss).
          Positioned.fill(
            child: IgnorePointer(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: dark ? 0.05 : 0.12),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          child ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}

/// Builds the translucent, frosted theme used for the picker surface. The
/// background colours are intentionally semi-opaque: the backdrop blur behind
/// them supplies the "glass" while keeping the calendar legible.
ThemeData _glassPickerTheme(BuildContext context) {
  final base = Theme.of(context);
  final cs = base.colorScheme;
  final dark = base.brightness == Brightness.dark;

  final frost =
      (dark ? const Color(0xFF20202E) : Colors.white).withValues(
    alpha: dark ? 0.58 : 0.80,
  );
  final border = Colors.white.withValues(alpha: dark ? 0.16 : 0.6);
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusLg + 4),
    side: BorderSide(color: border, width: 1.2),
  );

  WidgetStateProperty<Color?> selectedFill(Color selected, Color? rest) =>
      WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? selected : rest,
      );
  WidgetStateProperty<Color?> selectedText(Color selected, Color rest) =>
      WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? selected : rest,
      );

  return base.copyWith(
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: frost,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: shape,
    ),
    datePickerTheme: base.datePickerTheme.copyWith(
      backgroundColor: frost,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: shape,
      headerBackgroundColor: cs.primary.withValues(alpha: dark ? 0.30 : 0.16),
      headerForegroundColor: cs.onSurface,
      dividerColor: Colors.transparent,
      dayBackgroundColor: selectedFill(cs.primary, null),
      dayForegroundColor: selectedText(cs.onPrimary, cs.onSurface),
      dayOverlayColor:
          WidgetStatePropertyAll(cs.primary.withValues(alpha: 0.12)),
      todayBackgroundColor:
          WidgetStatePropertyAll(cs.primary.withValues(alpha: 0.10)),
      todayForegroundColor: selectedText(cs.onPrimary, cs.primary),
      todayBorder: BorderSide(color: cs.primary.withValues(alpha: 0.6)),
      yearBackgroundColor: selectedFill(cs.primary, null),
      yearForegroundColor: selectedText(cs.onPrimary, cs.onSurface),
    ),
    timePickerTheme: base.timePickerTheme.copyWith(
      backgroundColor: frost,
      elevation: 0,
      shape: shape,
      dialBackgroundColor: cs.primary.withValues(alpha: dark ? 0.22 : 0.12),
      dialHandColor: cs.primary,
      dialTextColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected) ? cs.onPrimary : cs.onSurface,
      ),
      hourMinuteColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? cs.primary.withValues(alpha: dark ? 0.34 : 0.20)
            : cs.onSurface.withValues(alpha: 0.06),
      ),
      hourMinuteTextColor: cs.onSurface,
      entryModeIconColor: cs.primary,
    ),
  );
}
