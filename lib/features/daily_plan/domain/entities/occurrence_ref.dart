/// A reference to one occurrence of a recurring [PlanSeries], encoded as a
/// stable synthetic id so the UI and use cases can target a specific day's
/// occurrence without it having a real database row.
///
/// Format: `"<seriesId>@<yyyy-mm-dd>"`. Series ids are UUIDs (no `@`), so a
/// one-off entry's plain UUID never parses as an occurrence — [tryParse]
/// returns null for it, which is how callers tell the two apart.
class OccurrenceRef {
  const OccurrenceRef({required this.seriesId, required this.date});

  final String seriesId;
  final DateTime date;

  /// The synthetic entry id for this occurrence.
  String toId() => '$seriesId@${_iso(date)}';

  /// Parses a synthetic occurrence id, or returns null if [id] isn't one
  /// (e.g. it's a one-off entry's UUID).
  static OccurrenceRef? tryParse(String id) {
    final at = id.lastIndexOf('@');
    if (at <= 0 || at == id.length - 1) return null;
    final seriesId = id.substring(0, at);
    final parsed = DateTime.tryParse(id.substring(at + 1));
    if (parsed == null) return null;
    return OccurrenceRef(
      seriesId: seriesId,
      date: DateTime(parsed.year, parsed.month, parsed.day),
    );
  }

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
