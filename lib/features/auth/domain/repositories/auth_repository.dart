import '../entities/app_user.dart';

/// Auth contract. Implementations throw a `Failure` on error.
abstract interface class AuthRepository {
  /// Emits the signed-in user, or null when signed out.
  Stream<AppUser?> authStateChanges();

  /// The signed-in user right now, or null.
  AppUser? currentUser();

  Future<AppUser> signIn({required String email, required String password});

  /// Creates the account and its `users/{uid}` profile.
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  });

  Future<void> signOut();

  /// Completes normally whether or not an account exists for [email].
  Future<void> sendPasswordReset(String email);

  Future<AppUser> updateDisplayName(String displayName);
}
