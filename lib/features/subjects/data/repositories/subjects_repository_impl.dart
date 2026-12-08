import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/picture_codec.dart';
import '../../domain/entities/subject.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../models/subject_model.dart';

class SubjectsRepositoryImpl implements SubjectsRepository {
  SubjectsRepositoryImpl(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Firestore saves writes to its local cache at once and syncs them later.
  /// Offline, a write's future only completes once the server confirms it,
  /// so after this delay the write is treated as queued (F2 § 7: no error).
  static const Duration _queuedAfter = Duration(seconds: 5);

  /// Firestore allows at most 500 writes per batch.
  static const int _batchSize = 500;

  CollectionReference<Map<String, dynamic>> get _subjects {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthFailure('You are signed out.');
    return _firestore.collection('users').doc(uid).collection('subjects');
  }

  @override
  Stream<List<Subject>> watchSubjects() {
    try {
      return _subjects
          .orderBy('createdAt')
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) =>
                    SubjectModel.fromMap(doc.id, doc.data()).toEntity())
                .toList(),
          )
          .handleError(
            (Object e) => throw _mapException(e as FirebaseException),
            test: (e) => e is FirebaseException,
          );
    } on Failure catch (f) {
      return Stream.error(f);
    }
  }

  @override
  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) =>
      _write(
        () => _subjects.add({
          'name': name,
          'colorValue': colorValue,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) =>
      _write(() => _subjects.doc(subjectId).update({'name': name}));

  @override
  Future<void> setCover({required String subjectId, Uint8List? bytes}) =>
      _write(
        () => _subjects.doc(subjectId).update({
          'cover':
              bytes == null ? FieldValue.delete() : PictureCodec.encode(bytes),
        }),
      );

  @override
  Future<void> deleteSubject(String subjectId) => _write(() async {
        final subject = _subjects.doc(subjectId);
        final notes = (await subject.collection('notes').get()).docs;
        for (var start = 0; start < notes.length; start += _batchSize) {
          final batch = _firestore.batch();
          for (final note in notes.skip(start).take(_batchSize)) {
            batch.delete(note.reference);
          }
          await batch.commit().timeout(_queuedAfter, onTimeout: () {});
        }
        await subject.delete();
        return null;
      });

  /// Runs [write], maps Firebase errors to a [Failure] and stops waiting
  /// once the write is queued offline.
  Future<void> _write(Future<Object?> Function() write) async {
    try {
      // `add` returns Future<DocumentReference>: drop its value first, or
      // the `onTimeout` callback fails a runtime type check.
      final Future<void> done = write().then((_) {});
      await done.timeout(_queuedAfter, onTimeout: () {});
    } on FirebaseException catch (e) {
      throw _mapException(e);
    }
  }

  Failure _mapException(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
        return const NetworkFailure('No connection. Try again.');
      case 'not-found':
        return const NotFoundFailure('This subject was deleted');
      case 'permission-denied':
        return const AuthFailure("You don't have access to this.");
      default:
        return const NetworkFailure('Something went wrong. Try again.');
    }
  }
}
