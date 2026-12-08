import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(
    this._auth,
    this._firestore, {
    this.queuedAfter = const Duration(seconds: 5),
  });

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Firestore saves writes to its local cache at once and syncs them later.
  /// Offline, a write's future only completes once the server confirms it,
  /// so after this delay the write is treated as queued (F2 § 7: no error).
  /// Shorter in tests.
  final Duration queuedAfter;

  CollectionReference<Map<String, dynamic>> _notes(String subjectId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthFailure('You are signed out.');
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('subjects')
        .doc(subjectId)
        .collection('notes');
  }

  @override
  Stream<List<Note>> watchNotes(String subjectId) {
    try {
      return _notes(subjectId)
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map(
                  (doc) => NoteModel.fromMap(
                    subjectId: subjectId,
                    id: doc.id,
                    map: doc.data(),
                  ).toEntity(),
                )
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
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      final doc = await _notes(subjectId).doc(noteId).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        throw const NotFoundFailure('This note was deleted');
      }
      return NoteModel.fromMap(
        subjectId: subjectId,
        id: doc.id,
        map: data,
      ).toEntity();
    } on FirebaseException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) =>
      _write(
        () => _notes(subjectId).add({
          'title': title,
          'content': content,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) =>
      _write(
        () => _notes(subjectId).doc(noteId).update({
          'title': title,
          'content': content,
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) =>
      _write(() => _notes(subjectId).doc(noteId).delete());

  @override
  Future<int> countNotes(String subjectId) async {
    try {
      // A plain query (not an aggregate count) also works from the cache.
      final snapshot = await _notes(subjectId).get();
      return snapshot.size;
    } on FirebaseException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  }) =>
      _write(
        () => _notes(subjectId).doc(noteId).update({
          'summary': summary,
          'summaryUpdatedAt': FieldValue.serverTimestamp(),
        }),
      );

  /// Runs [write], maps Firebase errors to a [Failure] and stops waiting
  /// once the write is queued offline.
  Future<void> _write(Future<Object?> Function() write) async {
    try {
      // `add` returns Future<DocumentReference>: drop its value first, or
      // the `onTimeout` callback fails a runtime type check and the save
      // never finishes.
      final Future<void> done = write().then((_) {});
      await done.timeout(queuedAfter, onTimeout: () {});
    } on FirebaseException catch (e) {
      throw _mapException(e);
    }
  }

  Failure _mapException(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
        return const NetworkFailure('No connection. Try again.');
      case 'not-found':
        return const NotFoundFailure('This note was deleted');
      case 'permission-denied':
        return const AuthFailure("You don't have access to this.");
      default:
        return const NetworkFailure('Something went wrong. Try again.');
    }
  }
}
