enum MealType {
  breakfast,
  lunch,
  dinner;

  static MealType fromIndex(int index) =>
      values[index < 0 || index >= values.length ? 0 : index];
}

/// One AI-recommended meal card (breakfast, lunch or dinner) with its
/// estimated nutrition.
class Meal {
  const Meal({
    required this.type,
    required this.title,
    this.description,
    this.calories = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    required this.updatedAt,
  });

  final MealType type;
  final String title;
  final String? description;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final DateTime updatedAt;

  Meal copyWith({
    String? title,
    String? Function()? description,
    int? calories,
    double? proteinG,
    double? carbsG,
    double? fatG,
    DateTime? updatedAt,
  }) {
    return Meal(
      type: type,
      title: title ?? this.title,
      description: description != null ? description() : this.description,
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
