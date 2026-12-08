import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late WatchAuthState watchAuthState;
  const user = AppUser(id: '1', email: 'a@b.co', displayName: 'Amira');

  setUp(() {
    repository = MockAuthRepository();
    watchAuthState = WatchAuthState(repository);
  });

  test('emits the repository auth states', () {
    when(
      () => repository.authStateChanges(),
    ).thenAnswer((_) => Stream.fromIterable([null, user]));

    expect(watchAuthState(), emitsInOrder([null, user]));
  });

  test('forwards stream errors', () {
    when(() => repository.authStateChanges()).thenAnswer(
      (_) => Stream.error(const AuthFailure('Something went wrong')),
    );

    expect(watchAuthState(), emitsError(isA<AuthFailure>()));
  });
}
