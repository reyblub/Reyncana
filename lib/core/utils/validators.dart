import 'date_utils.dart';
import 'number_format.dart';

/// Client-side validators matching PRD §5.2 server rules.
abstract final class AppValidators {
  static String? validateDisplayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter your display name.';
    if (trimmed.length > 60) return 'Use up to 60 characters for your display name.';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter your email.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? validatePassword(
    String? value, {
    bool requireMinLength = true,
  }) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Enter your password.';
    if (requireMinLength && raw.length < 8) {
      return 'Use at least 8 characters for your password.';
    }
    return null;
  }

  static String? validateWorkoutTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a session name.';
    if (trimmed.length > 80) return 'Use up to 80 characters for the session name.';
    return null;
  }

  static String? validateReps(String? value) {
    final parsed = AppNumberFormat.parseIntInput(value ?? '');
    if (parsed == null || parsed < 1 || parsed > 999) {
      return 'Enter 1–999 reps.';
    }
    return null;
  }

  static String? validateLoadKg(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = AppNumberFormat.parseDecimalInput(trimmed, maxDecimals: 2);
    if (parsed == null || parsed < 0 || parsed > 9999.99) {
      return 'Enter 0–9,999 kg with up to two decimals.';
    }
    return null;
  }

  static String? validateDistanceKm(String? value, {bool required = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Enter a distance in kilometres, such as 2.4.' : null;
    }
    final parsed = AppNumberFormat.parseDecimalInput(trimmed, maxDecimals: 3);
    if (parsed == null || parsed <= 0) {
      return 'Enter a distance greater than 0 km.';
    }
    return null;
  }

  static String? validateDurationMin(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Enter a duration.' : null;
    }
    final parsed = AppNumberFormat.parseIntInput(trimmed);
    if (parsed == null || parsed < 1 || parsed > 1440) {
      return 'Enter a duration between 1 and 1,440 minutes.';
    }
    return null;
  }

  static String? validateSteps(
    String? value, {
    bool required = false,
    bool allowZero = false,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Enter a step count, such as 2300.' : null;
    }
    final parsed = AppNumberFormat.parseIntInput(trimmed);
    final minVal = allowZero ? 0 : 1;
    if (parsed == null || parsed < minVal || parsed > 999999) {
      return 'Enter $minVal–999,999 steps.';
    }
    return null;
  }

  static String? validateJournalTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > 80) return 'Use up to 80 characters for the title.';
    return null;
  }

  static String? validateJournalBody(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Write a note before saving.';
    if (trimmed.length > 5000) return 'Use up to 5,000 characters for the note.';
    return null;
  }

  static String? validatePlanTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter an activity name.';
    if (trimmed.length > 80) return 'Use up to 80 characters for the activity name.';
    return null;
  }

  static String? validatePlanTimes(String? startTime, String? endTime) {
    if (endTime == null) return null;
    if (startTime == null) return 'Choose a start time first.';
    if (endTime.compareTo(startTime) <= 0) {
      return 'Choose an end time after the start time.';
    }
    return null;
  }

  static String? validatePastOrTodayDate(String key) {
    if (!AppDateUtils.isValidDateKey(key)) return 'Enter a valid date.';
    if (AppDateUtils.isFutureDateKey(key)) {
      return 'Choose today or an earlier date to log an entry.';
    }
    return null;
  }
}
