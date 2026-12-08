// ignore_for_file: subtype_of_sealed_class

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/data/repositories/notes_repository_impl.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockCollection extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

class MockDocument extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

void main() {
  late MockCollection notes;
  late NotesRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() {
    final auth = MockFirebaseAuth();
    final user = MockUser();
    final firestore = MockFirebaseFirestore();
    final users = MockCollection();
    final userDoc = MockDocument();
    final subjects = MockCollection();
    final subjectDoc = MockDocument();
    notes = MockCollection();

    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn('uid-1');
    when(() => firestore.collection('users')).thenReturn(users);
    when(() => users.doc('uid-1')).thenReturn(userDoc);
    when(() => userDoc.collection('subjects')).thenReturn(subjects);
    when(() => subjects.doc('s1')).thenReturn(subjectDoc);
    when(() => subjectDoc.collection('notes')).thenReturn(notes);

    repository = NotesRepositoryImpl(
      auth,
      firestore,
      queuedAfter: const Duration(milliseconds: 50),
    );
  });

  Future<void> create() => repository.createNote(
        subjectId: 's1',
        title: 'TCP',
        content: 'Handshake',
      );

  test('createNote completes when the write is confirmed', () async {
    when(() => notes.add(any())).thenAnswer((_) async => MockDocument());

    await expectLater(create(), completes);
  });

  test(
      'createNote completes (queued) when the write is never confirmed, '
      'instead of hanging on Save', () async {
    // Offline or slow: the DocumentReference future never completes.
    when(() => notes.add(any())).thenAnswer(
      (_) => Completer<DocumentReference<Map<String, dynamic>>>().future,
    );

    await expectLater(create(), completes);
  });

  test('createNote throws a Failure when Firestore refuses the write', () {
    when(() => notes.add(any())).thenAnswer(
      (_) => Future.error(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      ),
    );

    expect(create(), throwsA(isA<Failure>()));
  });
}
