import 'package:flutter/material.dart';

/// Pastel accent palette for plan entries, indexed by `PlanEntry.colorIndex`.
/// Keeps colour choices presentation-only (the domain stores just an index).
class PlanPalette {
  PlanPalette._();

  static const List<Color> colors = [
    Color(0xFF8F9AFE), // periwinkle
    Color(0xFF5AA9FF), // blue
    Color(0xFF58CC8A), // green
    Color(0xFFFFC93C), // amber
    Color(0xFFFF8A3D), // orange
    Color(0xFFFF7B7B), // coral
    Color(0xFFB57EDC), // lilac
    Color(0xFF4FC3F7), // cyan
  ];

  static Color at(int index) => colors[index % colors.length];
}

/// Formats minutes-from-midnight as `HH:mm`.
String formatMinuteOfDay(int minute) {
  final h = (minute ~/ 60) % 24;
  final m = minute % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

/// Converts a [TimeOfDay] to minutes from midnight.
int timeOfDayToMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

/// Converts minutes from midnight to a [TimeOfDay].
TimeOfDay minutesToTimeOfDay(int minute) =>
    TimeOfDay(hour: (minute ~/ 60) % 24, minute: minute % 60);
