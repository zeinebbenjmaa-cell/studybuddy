import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late SignIn signIn;
  const user = AppUser(id: '1', email: 'a@b.co', displayName: 'Amira');

  setUp(() {
    repository = MockAuthRepository();
    signIn = SignIn(repository);
  });

  test('signs in with a trimmed, lowercased email', () async {
    when(
      () => repository.signIn(email: 'a@b.co', password: 'secret123'),
    ).thenAnswer((_) async => user);

    final result = await signIn(email: '  A@B.co ', password: 'secret123');

    expect(result, user);
    verify(() => repository.signIn(email: 'a@b.co', password: 'secret123'));
  });

  test('throws the repository failure', () async {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('Wrong email or password'));

    expect(
      () => signIn(email: 'a@b.co', password: 'wrongpass'),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure and skips the repository when empty',
      () async {
    await expectLater(
      () => signIn(email: ' ', password: ''),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });
}
