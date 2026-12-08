import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/picture_codec.dart';
import '../../domain/entities/appearance.dart';
import '../../domain/repositories/appearance_repository.dart';
import '../models/appearance_model.dart';

class AppearanceRepositoryImpl implements AppearanceRepository {
  AppearanceRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Offline, a write only completes once the server confirms it; after
  /// this delay it is treated as queued (same as F2).
  static const Duration _queuedAfter = Duration(seconds: 5);

  DocumentReference<Map<String, dynamic>> get _user {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthFailure('You are signed out.');
    return _firestore.collection('users').doc(uid);
  }

  @override
  Stream<Appearance> watchAppearance() {
    try {
      return _user
          .snapshots()
          .map((snapshot) => AppearanceModel.fromMap(snapshot.data()))
          .handleError(
            (Object e) => throw _mapException(e as FirebaseException),
            test: (e) => e is FirebaseException,
          );
    } on Failure catch (f) {
      return Stream.error(f);
    }
  }

  @override
  Future<void> saveTheme({
    required int colorValue,
    required AppearanceMode mode,
  }) =>
      _merge(AppearanceModel.themeToMap(colorValue: colorValue, mode: mode));

  @override
  Future<void> setPhoto(Uint8List? bytes) => _merge({'photo': _picture(bytes)});

  @override
  Future<void> setBanner(Uint8List? bytes) =>
      _merge({'banner': _picture(bytes)});

  Object _picture(Uint8List? bytes) =>
      bytes == null ? FieldValue.delete() : PictureCodec.encode(bytes);

  Future<void> _merge(Map<String, Object?> fields) async {
    try {
      await _user
          .set(fields, SetOptions(merge: true))
          .timeout(_queuedAfter, onTimeout: () {});
    } on FirebaseException catch (e) {
      throw _mapException(e);
    }
  }

  Failure _mapException(FirebaseException e) => switch (e.code) {
        'unavailable' => const NetworkFailure('No connection. Try again.'),
        'permission-denied' =>
          const AuthFailure("You don't have access to this."),
        _ => const NetworkFailure('Something went wrong. Try again.'),
      };
}
