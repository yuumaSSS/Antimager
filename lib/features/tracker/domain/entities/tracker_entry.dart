/// One logged step of progress on a tracker — how the running total grew.
class TrackerEntry {
  const TrackerEntry({
    required this.id,
    required this.trackerId,
    required this.amount,
    this.note,
    required this.loggedAt,
  });

  final String id;
  final String trackerId;

  /// How much this entry added to the total (negative to correct a mistake).
  final double amount;

  final String? note;
  final DateTime loggedAt;
}
