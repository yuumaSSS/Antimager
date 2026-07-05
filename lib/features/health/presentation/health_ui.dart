import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/entities/health_profile.dart';
import '../domain/entities/meal.dart';

/// Presentation metadata for [MealType] — keeps the domain enum UI-free.
extension MealTypeUi on MealType {
  IconData get icon => switch (this) {
        MealType.breakfast => Icons.free_breakfast_rounded,
        MealType.lunch => Icons.lunch_dining_rounded,
        MealType.dinner => Icons.dinner_dining_rounded,
      };

  Color get color => switch (this) {
        MealType.breakfast => AppColors.accent,
        MealType.lunch => AppColors.success,
        MealType.dinner => AppColors.primary,
      };

  String label(AppLocalizations l) => switch (this) {
        MealType.breakfast => l.mealBreakfast,
        MealType.lunch => l.mealLunch,
        MealType.dinner => l.mealDinner,
      };
}

/// Presentation metadata for [BmiCategory].
extension BmiCategoryUi on BmiCategory {
  Color get color => switch (this) {
        BmiCategory.underweight => AppColors.quadrantSchedule,
        BmiCategory.normal => AppColors.success,
        BmiCategory.overweight => AppColors.quadrantDelegate,
        BmiCategory.obese => AppColors.danger,
      };

  String label(AppLocalizations l) => switch (this) {
        BmiCategory.underweight => l.bmiCategoryUnderweight,
        BmiCategory.normal => l.bmiCategoryNormal,
        BmiCategory.overweight => l.bmiCategoryOverweight,
        BmiCategory.obese => l.bmiCategoryObese,
      };
}

/// Presentation metadata for [Gender].
extension GenderUi on Gender {
  String label(AppLocalizations l) => switch (this) {
        Gender.male => l.genderMale,
        Gender.female => l.genderFemale,
      };

  IconData get icon => switch (this) {
        Gender.male => Icons.male_rounded,
        Gender.female => Icons.female_rounded,
      };
}
