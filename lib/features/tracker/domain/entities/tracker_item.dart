/// One checklist milestone on a tracker — a step the user ticks off toward the
/// goal. Progress is simply the share of these that are [done].
class TrackerItem {
  const TrackerItem({
    required this.id,
    required this.trackerId,
    required this.title,
    this.done = false,
    this.sortOrder = 0,
    required this.createdAt,
  });

  final String id;
  final String trackerId;
  final String title;
  final bool done;
  final int sortOrder;
  final DateTime createdAt;
}
