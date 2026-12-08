import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late SendPasswordReset sendPasswordReset;

  setUp(() {
    repository = MockAuthRepository();
    sendPasswordReset = SendPasswordReset(repository);
  });

  test('sends the reset email to the normalized address', () async {
    when(() => repository.sendPasswordReset(any())).thenAnswer((_) async {});

    await sendPasswordReset(' A@B.co ');

    verify(() => repository.sendPasswordReset('a@b.co')).called(1);
  });

  test('throws the repository failure', () async {
    when(
      () => repository.sendPasswordReset(any()),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => sendPasswordReset('a@b.co'), throwsA(isA<NetworkFailure>()));
  });

  test('throws ValidationFailure for an invalid email', () async {
    await expectLater(
      () => sendPasswordReset('not-an-email'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.sendPasswordReset(any()));
  });
}
