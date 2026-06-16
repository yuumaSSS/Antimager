import 'package:antimager/features/gamification/domain/services/level_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = LevelService(maxLevel: 100);

  test('level thresholds follow 25*(L-1)*L', () {
    expect(service.pointsToReach(1), 0);
    expect(service.pointsToReach(2), 50);
    expect(service.pointsToReach(3), 150);
    expect(service.pointsToReach(4), 300);
    expect(service.pointsToReach(5), 500);
  });

  test('levelFor picks the right level and progress', () {
    expect(service.levelFor(0).level, 1);
    expect(service.levelFor(49).level, 1);
    expect(service.levelFor(50).level, 2);
    expect(service.levelFor(149).level, 2);
    expect(service.levelFor(150).level, 3);

    final mid = service.levelFor(100); // level 2, floor 50, next 150
    expect(mid.level, 2);
    expect(mid.pointsIntoLevel, 50);
    expect(mid.pointsForLevel, 100);
    expect(mid.progress, closeTo(0.5, 1e-9));
    expect(mid.isMaxLevel, isFalse);
  });

  test('negative totals clamp to level 1', () {
    expect(service.levelFor(-10).level, 1);
  });

  test('max level caps progression and reports full progress', () {
    const small = LevelService(maxLevel: 3);
    final info = small.levelFor(1000000);
    expect(info.level, 3);
    expect(info.isMaxLevel, isTrue);
    expect(info.progress, 1);
  });
}
