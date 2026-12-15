/// Calendar date utilities operating on zone-independent `YYYY-MM-DD` strings
/// as required by PRD §5.3 and `.antigravityrules` §5.
abstract final class AppDateUtils {
  static const List<String> shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String todayKey() => formatDateKey(DateTime.now());

  static String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses `YYYY-MM-DD` into a local midday [DateTime] for calendar math only.
  static DateTime parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) {
      throw FormatException('Use the date format YYYY-MM-DD: $key');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
      12,
    );
  }

  static bool isValidDateKey(String key) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(key)) return false;
    final parts = key.split('-').map(int.parse).toList();
    final parsed = DateTime(parts[0], parts[1], parts[2]);
    return parsed.year == parts[0] &&
        parsed.month == parts[1] &&
        parsed.day == parts[2];
  }

  static bool isFutureDateKey(String key, {String? referenceToday}) {
    final today = referenceToday ?? todayKey();
    return key.compareTo(today) > 0;
  }

  static String dayLabel(
    String key, {
    bool weekday = false,
    bool includeYear = false,
    bool shortMonth = false,
  }) {
    final dt = parseDateKey(key);
    final prefix = weekday ? '${weekdays[dt.weekday - 1]}, ' : '';
    final monthName = shortMonth
        ? shortMonths[dt.month - 1]
        : months[dt.month - 1];
    final yearSuffix = includeYear ? ', ${dt.year}' : '';
    return '$prefix$monthName ${dt.day}$yearSuffix';
  }

  static String monthYearLabel(String yearMonth) {
    final parts = yearMonth.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    return '${months[month - 1]} $year';
  }

  /// Returns 7 `YYYY-MM-DD` keys (Monday..Sunday) containing [anchorKey].
  static List<String> weekDatesFor(String anchorKey) {
    final dt = parseDateKey(anchorKey);
    final monday = DateTime(dt.year, dt.month, dt.day - dt.weekday + 1, 12);
    return List<String>.generate(
      7,
      (i) => formatDateKey(
        DateTime(monday.year, monday.month, monday.day + i, 12),
      ),
      growable: false,
    );
  }

  static String shiftDays(String key, int deltaDays) {
    final dt = parseDateKey(key);
    return formatDateKey(DateTime(dt.year, dt.month, dt.day + deltaDays, 12));
  }

  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  /// Shifts month while retaining day number, clamping to end of shorter months
  /// (e.g., 2026-01-31 + 1 month → 2026-02-28 per desain.md §L08).
  static String shiftMonthRetainingDay(String key, int deltaMonths) {
    final dt = parseDateKey(key);
    final totalMonths = dt.year * 12 + (dt.month - 1) + deltaMonths;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final maxDay = daysInMonth(targetYear, targetMonth);
    final day = dt.day > maxDay ? maxDay : dt.day;
    return formatDateKey(DateTime(targetYear, targetMonth, day, 12));
  }
}
