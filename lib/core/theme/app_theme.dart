import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_spacing.dart';

/// Builds the light and dark [ThemeData] for Antimager.
///
/// A "Duolingo Tactile × Clean Productivity" design system: calm cloud-gray
/// (or deep slate-navy in dark mode) canvases, crisp outlined white/slate cards,
/// warm friendly `Nunito` typography, and purposeful colour accents that stay
/// fun, comfortable, and approachable for all ages.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = isDark ? _darkScheme : _lightScheme;
    final border = AppColors.outline(isDark);

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.transparent,
      splashFactory: InkSparkle.splashFactory,
    );

    // Nunito brings Duolingo's warm rounded friendliness while staying clean
    // and readable for dense schedules, forms, and all age groups.
    final text = GoogleFonts.nunitoTextTheme(base.textTheme);
    TextStyle? number(TextStyle? s) =>
        s?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4);
    TextStyle? title(TextStyle? s) =>
        s?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2);

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
    );
    final stadium = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.pill),
    );

    return base.copyWith(
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadePageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadePageTransitionsBuilder(),
          TargetPlatform.linux: FadePageTransitionsBuilder(),
          TargetPlatform.windows: FadePageTransitionsBuilder(),
          TargetPlatform.macOS: FadePageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle:
            title(text.titleLarge)?.copyWith(color: colorScheme.onSurface),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: BorderSide(color: border, width: AppSpacing.line),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: AppSpacing.line,
        space: AppSpacing.line,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          shape: buttonShape,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: border, width: AppSpacing.line),
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        hintStyle: TextStyle(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
        ),
        labelStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
        floatingLabelStyle: TextStyle(
          color: colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
        prefixIconColor: colorScheme.onSurfaceVariant,
        suffixIconColor: colorScheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(color: border, width: AppSpacing.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(color: colorScheme.error, width: AppSpacing.line),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(color: border, width: AppSpacing.line),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 3,
        focusElevation: 3,
        hoverElevation: 4,
        highlightElevation: 1,
        extendedTextStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
        shape: stadium,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: colorScheme.surface,
        selectedColor: colorScheme.primary,
        side: BorderSide(color: border, width: AppSpacing.line),
        shape: stadium,
        labelStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: TextStyle(
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.14),
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(color: colorScheme.onInverseSurface),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: colorScheme.primary.withValues(alpha: 0.18),
        thumbColor: colorScheme.primary,
        overlayColor: colorScheme.primary.withValues(alpha: 0.14),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimary;
          }
          return colorScheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primary;
          }
          return colorScheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return border;
        }),
      ),
      textTheme: text.copyWith(
        displayLarge: number(text.displayLarge),
        displayMedium: number(text.displayMedium),
        displaySmall: number(text.displaySmall),
        headlineLarge: number(text.headlineLarge),
        headlineMedium: title(text.headlineMedium),
        headlineSmall: title(text.headlineSmall),
        titleLarge: title(text.titleLarge),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: Color(0xFFFFFFFF),
    secondary: AppColors.success,
    onSecondary: Color(0xFFFFFFFF),
    tertiary: AppColors.accent,
    onTertiary: Color(0xFFFFFFFF),
    error: AppColors.danger,
    onError: Color(0xFFFFFFFF),
    surface: AppColors.paper,
    onSurface: AppColors.ink,
    onSurfaceVariant: Color(0xFF5B6576),
    outline: Color(0xFFE0E6F0),
    outlineVariant: Color(0xFFEDF1F7),
    primaryContainer: Color(0xFFE8EDFF),
    onPrimaryContainer: Color(0xFF1E3299),
    secondaryContainer: Color(0xFFE3F7E9),
    onSecondaryContainer: Color(0xFF145C2B),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF8FAFC),
    surfaceContainer: Color(0xFFF1F4F9),
    surfaceContainerHigh: Color(0xFFEAEFF6),
    surfaceContainerHighest: Color(0xFFE2E8F0),
    inverseSurface: Color(0xFF1E293B),
    onInverseSurface: Color(0xFFF8FAFC),
    inversePrimary: Color(0xFFBBC7FF),
    shadow: Color(0xFF0F172A),
    scrim: Color(0xFF0F172A),
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.primaryDark,
    onPrimary: Color(0xFFFFFFFF),
    secondary: AppColors.success,
    onSecondary: Color(0xFFFFFFFF),
    tertiary: AppColors.accent,
    onTertiary: Color(0xFF1F2937),
    error: Color(0xFFF87171),
    onError: Color(0xFF1F2937),
    surface: AppColors.paperDark,
    onSurface: AppColors.inkDark,
    onSurfaceVariant: Color(0xFF94A3B8),
    outline: Color(0xFF2D3B4B),
    outlineVariant: Color(0xFF22303F),
    primaryContainer: Color(0xFF26335A),
    onPrimaryContainer: Color(0xFFDCE4FF),
    secondaryContainer: Color(0xFF183827),
    onSecondaryContainer: Color(0xFFB7F0C9),
    surfaceContainerLowest: Color(0xFF0E141B),
    surfaceContainerLow: Color(0xFF17212C),
    surfaceContainer: Color(0xFF1C2733),
    surfaceContainerHigh: Color(0xFF23303E),
    surfaceContainerHighest: Color(0xFF2B3949),
    inverseSurface: Color(0xFFF1F5F9),
    onInverseSurface: Color(0xFF131B24),
    inversePrimary: AppColors.primary,
    shadow: Color(0xFF060A0F),
    scrim: Color(0xFF060A0F),
  );
}
