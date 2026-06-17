/// A snapshot of the user's level progression, derived from total points.
class LevelInfo {
  const LevelInfo({
    required this.level,
    required this.currentFloor,
    required this.nextTarget,
    required this.pointsIntoLevel,
    required this.pointsForLevel,
    required this.isMaxLevel,
  });

  /// Current level (>= 1).
  final int level;

  /// Cumulative points required to have reached [level].
  final int currentFloor;

  /// Cumulative points required to reach the next level
  /// (equals [currentFloor] at max level).
  final int nextTarget;

  /// Points earned within the current level (`total - currentFloor`).
  final int pointsIntoLevel;

  /// Points spanning the current level (`nextTarget - currentFloor`).
  final int pointsForLevel;

  /// Whether the user is at the highest level.
  final bool isMaxLevel;

  /// Progress through the current level, 0..1 (1.0 at max level).
  double get progress =>
      isMaxLevel || pointsForLevel == 0 ? 1 : pointsIntoLevel / pointsForLevel;
}

/// Pure level math (PRD §5 Nice to Have — level/rank from accumulated points).
///
/// The cumulative points required to *reach* level L is `25 * (L-1) * L`, so
/// each level costs 50 more than the previous (level 2 = 50, 3 = 150, 4 = 300…).
/// Levels are awarded purely on lifetime total points; spending points on
/// rewards does not reduce your level because the level is computed from the
/// live total — by design it tracks current standing, not lifetime earned.
class LevelService {
  const LevelService({this.maxLevel = 100});

  /// Highest attainable level (caps the progression).
  final int maxLevel;

  /// Cumulative points needed to reach [level].
  int pointsToReach(int level) => 25 * (level - 1) * level;

  /// Computes the [LevelInfo] for a points [total].
  LevelInfo levelFor(int total) {
    final points = total < 0 ? 0 : total;
    var level = 1;
    while (level < maxLevel && pointsToReach(level + 1) <= points) {
      level++;
    }
    final floor = pointsToReach(level);
    final isMax = level >= maxLevel;
    final next = isMax ? floor : pointsToReach(level + 1);
    return LevelInfo(
      level: level,
      currentFloor: floor,
      nextTarget: next,
      pointsIntoLevel: points - floor,
      pointsForLevel: next - floor,
      isMaxLevel: isMax,
    );
  }
}
