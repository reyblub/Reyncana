import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

/// Persists verified user profile metadata per UID locally (until /me API in M3).
class ProfileRepository {
  ProfileRepository(this._preferences);

  final SharedPreferences _preferences;

  static String _keyFor(String uid) => 'reyncana_profile_$uid';

  /// Resolves stored profile for [authProfile.uid], initializing calendarTimeZone once.
  UserProfile loadOrInitialize(UserProfile authProfile) {
    final raw = _preferences.getString(_keyFor(authProfile.uid));
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final storedTz = decoded['calendarTimeZone'] as String?;
        final storedName = decoded['displayName'] as String?;
        return authProfile.copyWith(
          displayName: storedName != null && storedName.trim().isNotEmpty
              ? storedName.trim()
              : authProfile.displayName,
          calendarTimeZone: storedTz != null && storedTz.isNotEmpty
              ? storedTz
              : 'Asia/Jakarta',
        );
      } catch (_) {}
    }

    final initialized = authProfile.copyWith(
      calendarTimeZone: _detectDeviceIanaTimeZone(),
    );
    saveLocal(initialized);
    return initialized;
  }

  Future<void> saveLocal(UserProfile profile) async {
    try {
      await _preferences.setString(
        _keyFor(profile.uid),
        jsonEncode({
          'uid': profile.uid,
          'displayName': profile.displayName.trim(),
          'email': profile.email,
          'emailVerified': profile.emailVerified,
          'calendarTimeZone': profile.calendarTimeZone,
        }),
      );
    } catch (_) {}
  }

  Future<void> clearLocal(String uid) async {
    try {
      await _preferences.remove(_keyFor(uid));
    } catch (_) {}
  }

  String _detectDeviceIanaTimeZone() {
    final offsetHours = DateTime.now().timeZoneOffset.inHours;
    return switch (offsetHours) {
      7 => 'Asia/Jakarta',
      8 => 'Asia/Makassar',
      9 => 'Asia/Jayapura',
      _ => 'Asia/Jakarta',
    };
  }
}
