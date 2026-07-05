enum Gender {
  male,
  female;

  static Gender fromIndex(int index) =>
      values[index < 0 || index >= values.length ? 0 : index];
}

enum BmiCategory { underweight, normal, overweight, obese }

/// The user's body measurements for the Health tab. BMI and its WHO category
/// are derived, never stored.
class HealthProfile {
  const HealthProfile({
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    this.useLocation = false,
    required this.updatedAt,
  });

  final Gender gender;
  final double heightCm;
  final double weightKg;

  /// Opt-in: meal recommendations may use the device location so dishes match
  /// what's commonly eaten where the user lives.
  final bool useLocation;

  final DateTime updatedAt;

  double get bmi {
    final meters = heightCm / 100;
    if (meters <= 0) return 0;
    return weightKg / (meters * meters);
  }

  BmiCategory get category {
    final value = bmi;
    if (value < 18.5) return BmiCategory.underweight;
    if (value < 25) return BmiCategory.normal;
    if (value < 30) return BmiCategory.overweight;
    return BmiCategory.obese;
  }

  HealthProfile copyWith({
    Gender? gender,
    double? heightCm,
    double? weightKg,
    bool? useLocation,
    DateTime? updatedAt,
  }) {
    return HealthProfile(
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      useLocation: useLocation ?? this.useLocation,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
