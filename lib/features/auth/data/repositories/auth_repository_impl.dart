import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/app_user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._auth,
    this._firestore, {
    this.queuedAfter = const Duration(seconds: 5),
  });

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// How long to wait for a Firestore write before treating it as queued
  /// offline. Shorter in tests.
  final Duration queuedAfter;

  /// True while [register] runs, so the router doesn't navigate before the
  /// `users/{uid}` profile exists.
  bool _registering = false;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<AppUser?> authStateChanges() => _auth
      .authStateChanges()
      .where((_) => !_registering)
      .map((user) => user == null ? null : _toAppUser(user));

  @override
  AppUser? currentUser() {
    final user = _auth.currentUser;
    return user == null ? null : _toAppUser(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _toAppUser(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    }
  }

  @override
  Future<AppUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    _registering = true;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      final model = AppUserModel(
        id: user.uid,
        email: email,
        displayName: displayName,
      );
      try {
        await _createProfile(user, model);
      } on Exception {
        try {
          await _createProfile(user, model);
        } on Exception {
          // No half-created account: remove it so the email can be used
          // again, then sign out (F1 § 7).
          try {
            await user.delete();
          } on Exception {
            // Best effort: signing out below still leaves no session.
          }
          await _auth.signOut();
          throw const AuthFailure(
            "We couldn't create your profile. Try again.",
          );
        }
      }
      return model.toEntity();
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } finally {
      _registering = false;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Same outcome whether or not the account exists (AC9).
      if (e.code == 'user-not-found') return;
      throw _mapAuthException(e);
    }
  }

  @override
  Future<AppUser> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthFailure('You are signed out.');
    try {
      // Offline, Firestore queues the write and its future only completes
      // once the server confirms it: stop waiting after a delay (as in F2).
      await _users.doc(user.uid).update({'displayName': displayName}).timeout(
        queuedAfter,
        onTimeout: () {},
      );
      await user.updateDisplayName(displayName);
      await user.reload();
      return AppUser(
        id: user.uid,
        email: user.email ?? '',
        displayName: displayName,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e);
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }
  }

  Future<void> _createProfile(User user, AppUserModel model) async {
    await user.updateDisplayName(model.displayName);
    await _users.doc(model.id).set({
      ...model.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  AppUser _toAppUser(User user) => AppUser(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? '',
      );

  Failure _mapAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return const AuthFailure('This email is already used');
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-credential':
      case 'invalid-email':
      case 'user-disabled':
        return const AuthFailure('Wrong email or password');
      case 'weak-password':
        return const AuthFailure('Choose a stronger password');
      case 'network-request-failed':
        return const NetworkFailure('No connection. Try again.');
      case 'too-many-requests':
        return const AuthFailure('Too many attempts. Wait a moment.');
      default:
        return const AuthFailure('Something went wrong. Try again.');
    }
  }

  Failure _mapFirestoreException(FirebaseException e) {
    if (e.code == 'unavailable') {
      return const NetworkFailure('No connection. Try again.');
    }
    return const AuthFailure('Something went wrong. Try again.');
  }
}
