import '../models/user_profile.dart';
import '../providers/auth_provider.dart';

/// Bridges [AuthProvider] operations to domain [UserProfile] snapshots.
class AuthRepository {
  AuthRepository(this._provider);

  final AuthProvider _provider;

  bool get isConfigured => _provider.isConfigured;

  UserProfile? get currentUser {
    final user = _provider.currentUser;
    return user == null ? null : _toProfile(user);
  }

  Stream<UserProfile?> watchSession() {
    return _provider.authStateChanges().map(
      (user) => user == null ? null : _toProfile(user),
    );
  }

  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final user = await _provider.signIn(
      email: email.trim(),
      password: password,
    );
    return _toProfile(user);
  }

  Future<UserProfile> signUp({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final user = await _provider.signUp(
      displayName: displayName.trim(),
      email: email.trim(),
      password: password,
    );
    return _toProfile(user);
  }

  Future<void> sendEmailVerification() => _provider.sendEmailVerification();

  Future<void> sendPasswordResetEmail(String email) =>
      _provider.sendPasswordResetEmail(email.trim());

  Future<UserProfile?> reloadUser({bool forceTokenRefresh = false}) async {
    final user = await _provider.reloadUser();
    if (user == null) return null;
    if (forceTokenRefresh) {
      await _provider.getIdToken(forceRefresh: true);
    }
    return _toProfile(user);
  }

  Future<String?> getIdToken({bool forceRefresh = false}) =>
      _provider.getIdToken(forceRefresh: forceRefresh);

  Future<UserProfile> updateDisplayName(String displayName) async {
    final user = await _provider.updateDisplayName(displayName.trim());
    return _toProfile(user);
  }

  Future<void> signOut() => _provider.signOut();

  UserProfile _toProfile(AuthUserSnapshot snapshot) {
    return UserProfile(
      uid: snapshot.uid,
      displayName: snapshot.displayName,
      email: snapshot.email,
      emailVerified: snapshot.emailVerified,
      calendarTimeZone: 'Asia/Jakarta',
    );
  }
}
