import 'package:antimager/features/daily_plan/domain/entities/occurrence_ref.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips a series id and date through the synthetic id', () {
    const seriesId = '3f1c9e0a-1b2c-4d5e-8f90-abcdef012345';
    final ref = OccurrenceRef(seriesId: seriesId, date: DateTime(2026, 6, 1));
    final id = ref.toId();

    final parsed = OccurrenceRef.tryParse(id);
    expect(parsed, isNotNull);
    expect(parsed!.seriesId, seriesId);
    expect(parsed.date, DateTime(2026, 6, 1));
  });

  test('drops any time component to a date-only value', () {
    final ref = OccurrenceRef(
      seriesId: 'abc',
      date: DateTime(2026, 6, 1, 13, 30),
    );
    expect(OccurrenceRef.tryParse(ref.toId())!.date, DateTime(2026, 6, 1));
  });

  test("a plain UUID (one-off entry id) doesn't parse as an occurrence", () {
    expect(
      OccurrenceRef.tryParse('3f1c9e0a-1b2c-4d5e-8f90-abcdef012345'),
      isNull,
    );
  });

  test('rejects malformed ids', () {
    expect(OccurrenceRef.tryParse('series@not-a-date'), isNull);
    expect(OccurrenceRef.tryParse('@2026-06-01'), isNull);
    expect(OccurrenceRef.tryParse('series@'), isNull);
  });
}
