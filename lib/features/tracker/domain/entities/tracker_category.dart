/// What a tracker is about. Drives the card's icon and accent colour, and lets
/// the user group goals (a student's study targets, a gamer's farming grind,
/// fitness reps, work output, or anything else).
enum TrackerCategory {
  study,
  gaming,
  fitness,
  work,
  other;

  static TrackerCategory fromIndex(int index) =>
      index >= 0 && index < values.length ? values[index] : TrackerCategory.other;
}
