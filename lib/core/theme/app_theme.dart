import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_spacing.dart';

/// Builds the light and dark [ThemeData] for Antimager (PRD §8).
///
/// Material 3, seeded from the brand color, styled playful neo-brutalist:
/// chunky display type, ink outlines on inputs/buttons, candy accents.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    );
    final isDark = brightness == Brightness.dark;
    final ink = AppColors.outline(isDark);

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      // Transparent so the app-wide AmbientBackground (confetti backdrop)
      // shows through every screen.
      scaffoldBackgroundColor: Colors.transparent,
    );

    // Nunito body (rounded, friendly) under Baloo 2 headings (chunky, bouncy)
    // — the type pairing that carries the playful neo-brutalist character.
    // Fetched + cached by google_fonts on first use; bundle as assets to go
    // fully offline.
    final rounded = GoogleFonts.nunitoTextTheme(base.textTheme);
    TextStyle? chunky(TextStyle? style) => style == null
        ? null
        : GoogleFonts.baloo2(textStyle: style)
            .copyWith(fontWeight: FontWeight.w700);

    return base.copyWith(
      // A subtle fade + slide on route changes (iOS keeps its native Cupertino
      // transition so edge swipe-back still works).
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.linux: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.windows: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.macOS: FadeSlidePageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: chunky(rounded.titleLarge)
            ?.copyWith(color: colorScheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: BorderSide(color: ink, width: AppSpacing.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            side: BorderSide(color: ink, width: AppSpacing.line),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface(isDark),
        hintStyle: TextStyle(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        floatingLabelStyle: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
        prefixIconColor: colorScheme.onSurfaceVariant,
        suffixIconColor: colorScheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(color: ink, width: AppSpacing.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide:
              const BorderSide(color: AppColors.danger, width: AppSpacing.line),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: const BorderSide(color: AppColors.danger, width: 2.5),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(color: ink, width: AppSpacing.line),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        extendedTextStyle: const TextStyle(fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: BorderSide(color: ink, width: AppSpacing.line),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide(color: ink, width: 1.5),
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      navigationBarTheme: NavigationBarThemeData(
        // Transparent: the bottom bar's sticker pill is provided by AppShell.
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor:
            colorScheme.primary.withValues(alpha: isDark ? 0.30 : 0.18),
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),
      textTheme: rounded.copyWith(
        displayLarge: chunky(rounded.displayLarge),
        displayMedium: chunky(rounded.displayMedium),
        displaySmall: chunky(rounded.displaySmall),
        headlineLarge: chunky(rounded.headlineLarge),
        headlineMedium: chunky(rounded.headlineMedium),
        headlineSmall: chunky(rounded.headlineSmall),
        titleLarge: chunky(rounded.titleLarge),
        titleMedium:
            rounded.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}
