import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late Register register;
  const user = AppUser(id: '1', email: 'a@b.co', displayName: 'Amira');

  setUp(() {
    repository = MockAuthRepository();
    register = Register(repository);
  });

  When<Future<AppUser>> stubRegister() => when(
        () => repository.register(
          displayName: any(named: 'displayName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );

  test('registers with trimmed name and normalized email', () async {
    stubRegister().thenAnswer((_) async => user);

    final result = await register(
      displayName: ' Amira ',
      email: ' A@B.co',
      password: 'secret123',
      confirmPassword: 'secret123',
    );

    expect(result, user);
    verify(
      () => repository.register(
        displayName: 'Amira',
        email: 'a@b.co',
        password: 'secret123',
      ),
    );
  });

  test('throws the repository failure', () async {
    stubRegister().thenThrow(const AuthFailure('This email is already used'));

    expect(
      () => register(
        displayName: 'Amira',
        email: 'a@b.co',
        password: 'secret123',
        confirmPassword: 'secret123',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure and makes no call when a field is invalid',
      () async {
    await expectLater(
      () => register(
        displayName: 'Amira',
        email: 'a@b.co',
        password: 'secret123',
        confirmPassword: 'different',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.register(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });
}
