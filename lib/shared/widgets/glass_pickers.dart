import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Sticker-styled date & time pickers (PRD §8 neo-brutalist aesthetic).
///
/// Thin wrappers over the Material [showDatePicker] / [showTimePicker] that
/// re-theme the picker surface to a solid paper panel with an ink outline and
/// the brand-primary selection colours, so the calendar matches the rest of the
/// app's sticker surfaces. (Kept the "Glass" names from the earlier liquid-glass
/// design so call sites didn't change.)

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
    builder: (context, child) => _StickerPickerShell(child: child),
  );
}

Future<TimeOfDay?> showGlassTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
}) {
  return showTimePicker(
    context: context,
    initialTime: initialTime,
    builder: (context, child) => _StickerPickerShell(child: child),
  );
}

class _StickerPickerShell extends StatelessWidget {
  const _StickerPickerShell({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _stickerPickerTheme(context),
      child: child ?? const SizedBox.shrink(),
    );
  }
}

ThemeData _stickerPickerTheme(BuildContext context) {
  final base = Theme.of(context);
  final cs = base.colorScheme;
  final dark = base.brightness == Brightness.dark;

  final fill = AppColors.surface(dark);
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
    side: BorderSide(color: AppColors.outline(dark), width: AppSpacing.line),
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
      backgroundColor: fill,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: shape,
    ),
    datePickerTheme: base.datePickerTheme.copyWith(
      backgroundColor: fill,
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
      backgroundColor: fill,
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
