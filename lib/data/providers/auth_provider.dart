import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';

import '../../core/constants/api_config.dart';
import '../../core/errors/api_exception.dart';

/// Immutable snapshot of the authenticated identity provider user.
class AuthUserSnapshot {
  const AuthUserSnapshot({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.emailVerified,
  });

  final String uid;
  final String email;
  final String displayName;
  final bool emailVerified;
}

/// Abstract authentication contract implemented by [FirebaseAuthProvider].
abstract class AuthProvider {
  bool get isConfigured;
  AuthUserSnapshot? get currentUser;
  Stream<AuthUserSnapshot?> authStateChanges();

  Future<AuthUserSnapshot> signIn({
    required String email,
    required String password,
  });

  Future<AuthUserSnapshot> signUp({
    required String displayName,
    required String email,
    required String password,
  });

  Future<void> sendEmailVerification();
  Future<void> sendPasswordResetEmail(String email);
  Future<AuthUserSnapshot?> reloadUser();
  Future<String?> getIdToken({bool forceRefresh = false});
  Future<AuthUserSnapshot> updateDisplayName(String displayName);
  Future<void> signOut();
}

/// Safely initializes Firebase from `google-services.json`, explicit dart-defines, or emulator config.
abstract final class FirebaseBootstrap {
  static bool _configured = false;
  static bool get isConfigured => _configured;

  static Future<bool> initialize() async {
    if (Firebase.apps.isNotEmpty) {
      _configured = true;
      await _configureEmulatorIfNeeded();
      return true;
    }

    try {
      if (ApiConfig.hasExplicitFirebaseOptions) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: ApiConfig.firebaseApiKey,
            appId: ApiConfig.firebaseAppId,
            messagingSenderId: ApiConfig.firebaseMessagingSenderId,
            projectId: ApiConfig.firebaseProjectId,
          ),
        );
      } else if (ApiConfig.firebaseAuthEmulatorHost.isNotEmpty) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: 'demo-emulator-api-key',
            appId: '1:000000000000:android:reyncana',
            messagingSenderId: '000000000000',
            projectId: 'reyncana-demo',
          ),
        );
      } else {
        await Firebase.initializeApp();
      }
      _configured = true;
      await _configureEmulatorIfNeeded();
      return true;
    } catch (_) {
      _configured = false;
      return false;
    }
  }

  static Future<void> _configureEmulatorIfNeeded() async {
    final hostPort = ApiConfig.firebaseAuthEmulatorHost.trim();
    if (hostPort.isEmpty) return;
    final parts = hostPort.split(':');
    final host = parts[0];
    final port = parts.length > 1 ? (int.tryParse(parts[1]) ?? 9099) : 9099;
    await fb.FirebaseAuth.instance.useAuthEmulator(host, port);
  }
}

/// Production [AuthProvider] backed by Firebase Authentication email/password.
class FirebaseAuthProvider implements AuthProvider {
  FirebaseAuthProvider();

  fb.FirebaseAuth get _auth {
    if (!isConfigured) {
      throw const ApiException(
        'Configure Firebase Authentication or start the Auth Emulator.',
      );
    }
    return fb.FirebaseAuth.instance;
  }

  @override
  bool get isConfigured =>
      FirebaseBootstrap.isConfigured || Firebase.apps.isNotEmpty;

  @override
  AuthUserSnapshot? get currentUser {
    if (!isConfigured) return null;
    final user = fb.FirebaseAuth.instance.currentUser;
    return user == null ? null : _mapUser(user);
  }

  @override
  Stream<AuthUserSnapshot?> authStateChanges() {
    if (!isConfigured) return Stream<AuthUserSnapshot?>.value(null);
    return fb.FirebaseAuth.instance.userChanges().map(
      (user) => user == null ? null : _mapUser(user),
    );
  }

  @override
  Future<AuthUserSnapshot> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw const ApiException('Could not sign in.');
      }
      return _mapUser(user);
    } on fb.FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<AuthUserSnapshot> signUp({
    required String displayName,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw const ApiException('Could not create the account.');
      }
      await user.updateDisplayName(displayName.trim());
      await user.reload();
      await user.sendEmailVerification();
      final refreshed = _auth.currentUser ?? user;
      return _mapUser(refreshed);
    } on fb.FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw const ApiException('Sign in to continue.');
      }
      await user.sendEmailVerification();
    } on fb.FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on fb.FirebaseAuthException catch (e) {
      // Never disclose whether an email exists in the provider (PRD R01).
      if (e.code == 'user-not-found') return;
      throw _mapException(e);
    }
  }

  @override
  Future<AuthUserSnapshot?> reloadUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;
      await user.reload();
      final refreshed = _auth.currentUser;
      return refreshed == null ? null : _mapUser(refreshed);
    } on fb.FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    if (!isConfigured) return null;
    final user = _auth.currentUser;
    if (user == null) return null;
    return user.getIdToken(forceRefresh);
  }

  @override
  Future<AuthUserSnapshot> updateDisplayName(String displayName) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw const ApiException(
          'Sign in again to continue.',
          statusCode: 401,
        );
      }
      await user.updateDisplayName(displayName.trim());
      await user.reload();
      final refreshed = _auth.currentUser ?? user;
      return _mapUser(refreshed);
    } on fb.FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<void> signOut() async {
    if (!isConfigured) return;
    await _auth.signOut();
  }

  AuthUserSnapshot _mapUser(fb.User user) {
    return AuthUserSnapshot(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : (user.email ?? 'Reyncana User'),
      emailVerified: user.emailVerified,
    );
  }

  ApiException _mapException(fb.FirebaseAuthException e) {
    return switch (e.code) {
      'invalid-email' => const ApiException(
        'Enter a valid email address.',
        statusCode: 422,
        fields: {'email': 'Enter a valid email address.'},
      ),
      'user-not-found' || 'wrong-password' || 'invalid-credential' =>
        const ApiException('Incorrect email or password.', statusCode: 401),
      'user-disabled' => const ApiException(
        'This account is disabled.',
        statusCode: 403,
      ),
      'email-already-in-use' => const ApiException(
        'This email is already registered.',
        statusCode: 409,
        fields: {'email': 'This email belongs to another account.'},
      ),
      'weak-password' => const ApiException(
        'Use at least 8 characters for your password.',
        statusCode: 422,
        fields: {'password': 'Use at least 8 characters for your password.'},
      ),
      'too-many-requests' => const ApiException(
        'Too many attempts. Wait a moment and try again.',
        statusCode: 429,
        retryAfterSec: 60,
      ),
      'network-request-failed' => const ApiException(
        'Check your connection and try again.',
      ),
      _ => ApiException(e.message ?? 'Authentication failed.'),
    };
  }
}
