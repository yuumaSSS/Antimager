/// A geographic place attached to a daily-plan entry or series — "where" the
/// time block happens (daily-plan location feature).
///
/// Immutable and framework-free: it carries the raw [latitude]/[longitude] the
/// user picked on the map plus an optional human-readable [name] (a reverse-
/// geocoded address or a label the user typed). The presentation layer renders
/// it with Google Maps; the domain stays map-agnostic.
class PlanLocation {
  const PlanLocation({
    required this.latitude,
    required this.longitude,
    this.name,
  });

  final double latitude;
  final double longitude;

  /// A label or address for the point; null when only coordinates are known.
  final String? name;

  /// What to show the user: the [name], or the coordinates if there is none.
  String get label =>
      (name != null && name!.trim().isNotEmpty) ? name!.trim() : coordinates;

  /// `lat, lng` rounded to 5 decimals (~1 m) for compact display.
  String get coordinates =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  PlanLocation copyWith({double? latitude, double? longitude, String? name}) {
    return PlanLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      name: name ?? this.name,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PlanLocation &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.name == name;

  @override
  int get hashCode => Object.hash(latitude, longitude, name);
}
