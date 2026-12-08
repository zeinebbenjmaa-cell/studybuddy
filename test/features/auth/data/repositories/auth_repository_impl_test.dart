// ignore_for_file: subtype_of_sealed_class

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/data/repositories/auth_repository_impl.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockUserCredential extends Mock implements UserCredential {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockCollection extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

class MockDocument extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

void main() {
  late MockFirebaseAuth auth;
  late MockUser user;
  late MockDocument document;
  late AuthRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() {
    auth = MockFirebaseAuth();
    user = MockUser();
    document = MockDocument();
    final firestore = MockFirebaseFirestore();
    final users = MockCollection();
    final credential = MockUserCredential();

    when(() => user.uid).thenReturn('uid-1');
    when(() => user.email).thenReturn('ada@example.com');
    when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
    when(() => user.reload()).thenAnswer((_) async {});
    when(() => user.delete()).thenAnswer((_) async {});
    when(() => credential.user).thenReturn(user);
    when(
      () => auth.createUserWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => credential);
    when(() => auth.signOut()).thenAnswer((_) async {});
    when(() => auth.currentUser).thenReturn(user);
    when(() => firestore.collection('users')).thenReturn(users);
    when(() => users.doc('uid-1')).thenReturn(document);

    repository = AuthRepositoryImpl(
      auth,
      firestore,
      queuedAfter: const Duration(milliseconds: 50),
    );
  });

  Future<void> register() => repository.register(
        displayName: 'Ada',
        email: 'ada@example.com',
        password: 'password1',
      );

  group('register', () {
    test('creates the users/{uid} profile and returns the user', () async {
      when(() => document.set(any())).thenAnswer((_) async {});

      await register();

      verify(() => document.set(any())).called(1);
      verifyNever(() => user.delete());
    });

    test(
        'deletes the new account and signs out when the profile '
        'cannot be saved twice', () async {
      when(() => document.set(any())).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );

      await expectLater(register(), throwsA(isA<AuthFailure>()));

      verify(() => document.set(any())).called(2);
      verify(() => user.delete()).called(1);
      verify(() => auth.signOut()).called(1);
    });
  });

  group('updateDisplayName', () {
    test('returns the new name when the write is queued offline', () async {
      // Offline: the write future never completes.
      when(() => document.update(any())).thenAnswer(
        (_) => Completer<void>().future,
      );

      final updated = await repository.updateDisplayName('Grace');

      expect(updated.displayName, 'Grace');
      verify(() => user.updateDisplayName('Grace')).called(1);
    });

    test('throws a Failure when Firestore refuses the write', () async {
      when(() => document.update(any())).thenThrow(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      );

      await expectLater(
        repository.updateDisplayName('Grace'),
        throwsA(isA<Failure>()),
      );
    });
  });
}
