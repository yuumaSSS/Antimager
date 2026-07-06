import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../app/tab_visits.dart';
import '../../../../app/widgets/nav_wheel.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/widgets/pop_in.dart';
import '../../../onboarding/presentation/tour.dart';
import '../../domain/entities/health_profile.dart';
import '../../domain/entities/meal.dart';
import '../health_ui.dart';
import '../providers/health_providers.dart';
import '../widgets/bmi_form_sheet.dart';

/// The Health tab: the user's BMI (gender, height, weight) and, below it, the
/// AI-recommended breakfast/lunch/dinner cards with the day's total nutrition.
/// Setting or changing the BMI info automatically asks the AI coach for a
/// fresh meal plan; individual meals can also be changed by asking the coach
/// in the chat tab.
class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(healthProfileProvider).valueOrNull;
    final meals = ref.watch(mealsProvider).valueOrNull ?? const <Meal>[];
    final generating = ref.watch(mealGenerationProvider);
    // Folding the visit count into the PopIn keys remounts them, so the
    // entrance replays every time this tab is opened.
    final visit = ref.watch(tabVisitProvider(AppTabs.health));

    return Scaffold(
      appBar: glassAppBar(
        // Top-anchored title with the tooltip dropped into the body, so the
        // tour never spills into the status bar.
        title: tourStep(
          context,
          key: TourKeys.health,
          title: l.tourHealthTitle,
          description: l.tourHealthBody,
          tooltipPosition: TooltipPosition.bottom,
          child: Text(l.navHealth),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            // tourStep stays outside the PopIn: the visit-keyed remount swaps
            // only the child, so the showcase target survives tab switches.
            tourStep(
              context,
              key: TourKeys.healthBmi,
              title: l.tourHealthBmiTitle,
              description: l.tourHealthBmiBody,
              tooltipPosition: TooltipPosition.bottom,
              child: PopIn(
                key: ValueKey('health-bmi-$visit'),
                child: profile == null
                    ? _NoProfileCard(
                        onSet: () => _editProfile(context, ref, null))
                    : _BmiCard(
                        profile: profile,
                        onEdit: () => _editProfile(context, ref, profile),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            PopIn(
              key: ValueKey('health-meals-title-$visit'),
              delay: const Duration(milliseconds: 40),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.healthMealsTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (profile != null)
                    generating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : IconButton(
                            icon: const Icon(Icons.refresh_rounded),
                            tooltip: l.mealsRegenerate,
                            onPressed: () => _generate(context, ref),
                          ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (generating)
              PopIn(
                key: ValueKey('health-generating-$visit'),
                delay: const Duration(milliseconds: 80),
                child: GlassContainer(
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          l.mealsGenerating,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (meals.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xl),
                child: PopIn(
                  key: ValueKey('health-empty-$visit'),
                  delay: const Duration(milliseconds: 80),
                  child: EmptyState(
                    icon: Icons.restaurant_rounded,
                    title: l.mealsEmptyTitle,
                    message: l.mealsEmptyMessage,
                  ),
                ),
              )
            else ...[
              PopIn(
                key: ValueKey('health-totals-$visit'),
                delay: const Duration(milliseconds: 80),
                child: _TotalsCard(meals: meals),
              ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < meals.length; i++) ...[
                PopIn(
                  key: ValueKey('health-meal-$visit-${meals[i].type.name}'),
                  delay: Duration(milliseconds: 120 + 50 * i),
                  child: _MealCard(meal: meals[i]),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              PopIn(
                key: ValueKey('health-hint-$visit'),
                delay: const Duration(milliseconds: 280),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Text(
                    l.healthChatHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _editProfile(
    BuildContext context,
    WidgetRef ref,
    HealthProfile? existing,
  ) async {
    final saved = await showBmiFormSheet(context, existing: existing);
    if (saved == true && context.mounted) await _generate(context, ref);
  }

  /// When the profile opts into location, verifies the device's location
  /// service is on and the permission granted before generating. If either is
  /// missing the user decides: generate without location, or cancel and fix
  /// it first — instead of silently getting non-local dishes.
  Future<bool> _confirmLocation(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(healthProfileProvider).valueOrNull;
    if (profile == null || !profile.useLocation) return true;

    final serviceOn = await Geolocator.isLocationServiceEnabled();
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    final granted = permission != LocationPermission.denied &&
        permission != LocationPermission.deniedForever;
    if (serviceOn && granted) return true;

    if (!context.mounted) return false;
    final l = AppLocalizations.of(context);
    return showConfirmDialog(
      context,
      title: l.healthLocationUnavailableTitle,
      message: serviceOn
          ? l.healthLocationDeniedMessage
          : l.healthLocationServiceOffMessage,
      confirmLabel: l.healthGenerateAnyway,
    );
  }

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    if (!await _confirmLocation(context, ref)) return;
    if (!context.mounted) return;
    final failure =
        await ref.read(mealGenerationProvider.notifier).generate();
    if (!context.mounted) return;
    final l = AppLocalizations.of(context);
    // These toasts show on the tab itself, so lift them clear of the floating
    // nav pill (the default position would land right on top of it).
    switch (failure) {
      case null:
        showGlassSnackBar(context, l.mealsGenerated,
            kind: GlassSnackKind.success, bottomOffset: NavWheelDock.clearance);
      case AiNotConfiguredFailure():
        showGlassSnackBar(context, l.healthAiNotConfigured,
            bottomOffset: NavWheelDock.clearance);
      default:
        showGlassSnackBar(context, failure.message,
            kind: GlassSnackKind.error, bottomOffset: NavWheelDock.clearance);
    }
  }
}

class _NoProfileCard extends StatelessWidget {
  const _NoProfileCard({required this.onSet});

  final VoidCallback onSet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    return GlassContainer(
      tint: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.monitor_heart_rounded,
                  color: AppColors.primary, size: 32),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  l.bmiNoProfileTitle,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l.bmiNoProfileMessage, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          DepthButton(
            label: l.bmiSetButton,
            icon: Icons.edit_rounded,
            onPressed: onSet,
          ),
        ],
      ),
    );
  }
}

class _BmiCard extends StatelessWidget {
  const _BmiCard({required this.profile, required this.onEdit});

  final HealthProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final category = profile.category;

    return GlassContainer(
      tint: category.color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.bmiCardTitle, style: theme.textTheme.titleMedium),
              ),
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                tooltip: l.edit,
                onPressed: onEdit,
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                profile.bmi.toStringAsFixed(1),
                style: theme.textTheme.displaySmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: category.color,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(
                    color: AppColors.outline(
                        theme.brightness == Brightness.dark),
                    width: AppSpacing.line,
                  ),
                ),
                child: Text(
                  category.label(l),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _BmiScaleBar(bmi: profile.bmi, category: category),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l.bmiBodySummary(
              profile.gender.label(l),
              profile.heightCm.toStringAsFixed(0),
              profile.weightKg.toStringAsFixed(
                  profile.weightKg == profile.weightKg.roundToDouble() ? 0 : 1),
            ),
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// A sticker-style BMI scale: the four WHO ranges as candy-colored segments
/// with a knob gliding to the user's value, so the number gets a place on the
/// spectrum at a glance.
class _BmiScaleBar extends StatelessWidget {
  const _BmiScaleBar({required this.bmi, required this.category});

  final double bmi;
  final BmiCategory category;

  /// Display window of the scale; values outside clamp to the ends.
  static const _min = 15.0;
  static const _max = 40.0;

  /// WHO category boundaries shown as tick labels.
  static const _stops = [18.5, 25.0, 30.0];

  static double _fraction(double value) =>
      ((value - _min) / (_max - _min)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    final segments = [
      (_stops[0] - _min, BmiCategory.underweight.color),
      (_stops[1] - _stops[0], BmiCategory.normal.color),
      (_stops[2] - _stops[1], BmiCategory.overweight.color),
      (_max - _stops[2], BmiCategory.obese.color),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 24,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 12,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(
                    color: AppColors.outline(dark),
                    width: AppSpacing.line,
                  ),
                ),
                child: Row(
                  // Stretch, or the childless ColoredBoxes size to zero height
                  // and the segments never paint.
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (span, color) in segments)
                      Expanded(
                        flex: (span * 10).round(),
                        child: ColoredBox(color: color),
                      ),
                  ],
                ),
              ),
              AnimatedAlign(
                alignment: Alignment(_fraction(bmi) * 2 - 1, 0),
                duration: reduceMotion ? Duration.zero : AppMotion.medium,
                curve: AppMotion.emphasized,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.surface(dark),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.outline(dark),
                      width: AppSpacing.line,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadow(dark),
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: category.color,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox(width: 9, height: 9),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 16,
          child: Stack(
            children: [
              for (final stop in _stops)
                Align(
                  alignment: Alignment(_fraction(stop) * 2 - 1, 0),
                  child: Text(
                    stop == stop.roundToDouble()
                        ? stop.toStringAsFixed(0)
                        : stop.toString(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.meals});

  final List<Meal> meals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);

    var kcal = 0;
    double protein = 0, carbs = 0, fat = 0;
    for (final m in meals) {
      kcal += m.calories;
      protein += m.proteinG;
      carbs += m.carbsG;
      fat += m.fatG;
    }

    return GlassContainer(
      tint: AppColors.accent,
      child: Row(
        children: [
          const Icon(Icons.local_fire_department_rounded,
              color: AppColors.streak, size: 30),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.healthTotalsTitle, style: theme.textTheme.bodySmall),
                Text(
                  l.mealCalories(kcal),
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          _MacroColumn(label: l.macroProtein, grams: protein),
          const SizedBox(width: AppSpacing.md),
          _MacroColumn(label: l.macroCarbs, grams: carbs),
          const SizedBox(width: AppSpacing.md),
          _MacroColumn(label: l.macroFat, grams: fat),
        ],
      ),
    );
  }
}

class _MacroColumn extends StatelessWidget {
  const _MacroColumn({required this.label, required this.grams});

  final String label;
  final double grams;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          l.gramsValue(grams.toStringAsFixed(0)),
          style:
              theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final type = meal.type;

    return DepthCard(
      borderColor: type.color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: type.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(type.icon, color: type.color, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(type.label(l), style: theme.textTheme.bodySmall),
                    Text(
                      meal.title,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l.mealCalories(meal.calories),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.streak,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          if (meal.description != null && meal.description!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              meal.description!,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _MacroChip(
                label: l.macroProtein,
                grams: meal.proteinG,
                color: AppColors.success,
              ),
              _MacroChip(
                label: l.macroCarbs,
                grams: meal.carbsG,
                color: AppColors.quadrantSchedule,
              ),
              _MacroChip(
                label: l.macroFat,
                grams: meal.fatG,
                color: AppColors.quadrantDelegate,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  const _MacroChip({
    required this.label,
    required this.grams,
    required this.color,
  });

  final String label;
  final double grams;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Text(
        '$label ${l.gramsValue(grams.toStringAsFixed(0))}',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
