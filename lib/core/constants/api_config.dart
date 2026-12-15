/// API and Firebase configuration constants matching Architecture.md §4 and PRD §7.2.
abstract final class ApiConfig {
  static const useFirebase = bool.fromEnvironment('USE_FIREBASE');
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/api/v1',
  );

  /// Optional Firebase Authentication Emulator host:port (e.g. `10.0.2.2:9099`).
  static const String firebaseAuthEmulatorHost = String.fromEnvironment(
    'FIREBASE_AUTH_EMULATOR_HOST',
    defaultValue: '',
  );

  static const String firebaseApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: '',
  );
  static const String firebaseAppId = String.fromEnvironment(
    'FIREBASE_APP_ID',
    defaultValue: '',
  );
  static const String firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '',
  );
  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: '',
  );

  static bool get hasExplicitFirebaseOptions =>
      firebaseApiKey.isNotEmpty &&
      firebaseAppId.isNotEmpty &&
      firebaseProjectId.isNotEmpty;

  static const Duration requestTimeout = Duration(seconds: 8);
  static const Duration searchDebounce = Duration(milliseconds: 250);
  static const int pageSize = 20;
}
