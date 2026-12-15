/// English display formatting with support for both decimal input separators.
abstract final class AppNumberFormat {
  /// Formats integer counts with comma grouping (e.g., `2,300`).
  static String formatInt(int value) {
    final negative = value < 0;
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      if (i > 0 && posFromEnd % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return negative ? '-$buffer' : buffer.toString();
  }

  static String formatSteps(int steps) => '${formatInt(steps)} steps';

  /// Formats decimal values with a decimal point (e.g., `2.4`).
  static String formatDecimal(double value, {int maxDecimals = 2}) {
    if (value == value.truncateToDouble()) {
      return formatInt(value.toInt());
    }
    var fixed = value.toStringAsFixed(maxDecimals);
    fixed = fixed
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
    return fixed;
  }

  static String formatKmFromMeters(int meters) =>
      '${formatDecimal(meters / 1000.0, maxDecimals: 3)} km';

  static String formatKgFromGrams(int grams) =>
      '${formatDecimal(grams / 1000.0, maxDecimals: 2)} kg';

  static int kmToMeters(double km) => (km * 1000).round();

  static int kgToGrams(double kg) => (kg * 1000).round();

  /// Parses decimal text accepting both `,` and `.` (PRD §5.2).
  /// Returns null if empty or invalid (e.g., multiple decimal separators).
  static double? parseDecimalInput(String raw, {int maxDecimals = 3}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final dotCount = '.'.allMatches(trimmed).length;
    final commaCount = ','.allMatches(trimmed).length;
    if (dotCount + commaCount > 1) return null;
    final normalized = trimmed.replaceAll(',', '.');
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(normalized)) return null;
    final parts = normalized.split('.');
    if (parts.length == 2 && parts[1].length > maxDecimals) return null;
    final value = double.tryParse(normalized);
    if (value == null || !value.isFinite) return null;
    return value;
  }

  static int? parseIntInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) return null;
    return int.tryParse(trimmed);
  }
}
