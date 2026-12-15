/// Domain model for authenticated user profile matching PRD §7.1 & Architecture §6.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.emailVerified,
    required this.calendarTimeZone,
  });

  final String uid;
  final String displayName;
  final String email;
  final bool emailVerified;
  final String calendarTimeZone;

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'R';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String,
      displayName: json['displayName'] as String,
      email: json['email'] as String,
      emailVerified: json['emailVerified'] as bool? ?? false,
      calendarTimeZone: json['calendarTimeZone'] as String? ?? 'Asia/Jakarta',
    );
  }

  /// Sends only mutable client fields (`displayName`, `calendarTimeZone`) per PRD §7.2.
  Map<String, dynamic> toJson() => {
    'displayName': displayName.trim(),
    'calendarTimeZone': calendarTimeZone,
  };

  UserProfile copyWith({
    String? uid,
    String? displayName,
    String? email,
    bool? emailVerified,
    String? calendarTimeZone,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      emailVerified: emailVerified ?? this.emailVerified,
      calendarTimeZone: calendarTimeZone ?? this.calendarTimeZone,
    );
  }
}
