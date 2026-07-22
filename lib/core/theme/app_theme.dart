import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_spacing.dart';

/// Builds the light and dark [ThemeData] for Antimager.
///
/// A Mibu-inspired minimalist monochrome system: pure white (near-black in dark)
/// canvases, the bold rounded-geometric Poppins type family, fully-rounded pill
/// chips and buttons, solid-black selection states, big bold numbers and very
/// flat, airy surfaces. No colour — hierarchy comes from weight, contrast and
/// whitespace.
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

    // Poppins throughout — a bold, friendly, geometric sans. Big figures get a
    // heavy weight and tight tracking; labels a clean medium.
    final text = GoogleFonts.poppinsTextTheme(base.textTheme);
    TextStyle? number(TextStyle? s) =>
        s?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5);
    TextStyle? title(TextStyle? s) =>
        s?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.2);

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
          shape: stadium,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          shape: stadium,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: border, width: AppSpacing.line),
          shape: stadium,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        hintStyle: TextStyle(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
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
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(color: colorScheme.error, width: AppSpacing.line),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          borderSide: BorderSide(color: border, width: AppSpacing.line),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 3,
        highlightElevation: 1,
        extendedTextStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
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
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: TextStyle(
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.w600,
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
        indicatorColor: colorScheme.onSurface.withValues(alpha: 0.08),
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
        inactiveTrackColor: colorScheme.onSurface.withValues(alpha: 0.12),
        thumbColor: colorScheme.primary,
        overlayColor: colorScheme.primary.withValues(alpha: 0.12),
      ),
      textTheme: text.copyWith(
        displayLarge: number(text.displayLarge),
        displayMedium: number(text.displayMedium),
        displaySmall: number(text.displaySmall),
        headlineLarge: number(text.headlineLarge),
        headlineMedium: title(text.headlineMedium),
        headlineSmall: title(text.headlineSmall),
        titleLarge: title(text.titleLarge),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.ink,
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF2E2E2E),
    onSecondary: Color(0xFFFFFFFF),
    tertiary: Color(0xFF8A8A8A),
    onTertiary: Color(0xFFFFFFFF),
    error: Color(0xFF6E6E6E),
    onError: Color(0xFFFFFFFF),
    surface: AppColors.paper,
    onSurface: AppColors.ink,
    onSurfaceVariant: Color(0xFF757575),
    outline: Color(0xFFEAEAEA),
    outlineVariant: Color(0xFFF0F0F0),
    primaryContainer: Color(0xFFF2F2F2),
    onPrimaryContainer: AppColors.ink,
    secondaryContainer: Color(0xFFF2F2F2),
    onSecondaryContainer: AppColors.ink,
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFAFAFA),
    surfaceContainer: Color(0xFFF6F6F6),
    surfaceContainerHigh: Color(0xFFF1F1F1),
    surfaceContainerHighest: Color(0xFFECECEC),
    inverseSurface: AppColors.ink,
    onInverseSurface: Color(0xFFF6F6F6),
    inversePrimary: Color(0xFFF6F6F6),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.inkDark,
    onPrimary: AppColors.ink,
    secondary: Color(0xFFD0D0D0),
    onSecondary: AppColors.ink,
    tertiary: Color(0xFF8A8A8A),
    onTertiary: AppColors.ink,
    error: Color(0xFF9A9A9A),
    onError: AppColors.ink,
    surface: AppColors.paperDark,
    onSurface: AppColors.inkDark,
    onSurfaceVariant: Color(0xFF9A9A9A),
    outline: Color(0xFF262626),
    outlineVariant: Color(0xFF1E1E1E),
    primaryContainer: Color(0xFF262626),
    onPrimaryContainer: AppColors.inkDark,
    secondaryContainer: Color(0xFF1F1F1F),
    onSecondaryContainer: AppColors.inkDark,
    surfaceContainerLowest: Color(0xFF000000),
    surfaceContainerLow: Color(0xFF101010),
    surfaceContainer: Color(0xFF161616),
    surfaceContainerHigh: Color(0xFF1C1C1C),
    surfaceContainerHighest: Color(0xFF222222),
    inverseSurface: AppColors.inkDark,
    onInverseSurface: AppColors.ink,
    inversePrimary: AppColors.ink,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );
}
