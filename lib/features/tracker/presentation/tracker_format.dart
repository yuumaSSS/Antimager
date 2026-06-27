/// Formats a tracker amount without a trailing `.0` for whole numbers, so "12"
/// shows as "12" and "1.5" stays "1.5".
String formatTrackerAmount(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}
