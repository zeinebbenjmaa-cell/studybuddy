import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late UpdateDisplayName updateDisplayName;
  const user = AppUser(id: '1', email: 'a@b.co', displayName: 'Nour');

  setUp(() {
    repository = MockAuthRepository();
    updateDisplayName = UpdateDisplayName(repository);
  });

  test('saves the trimmed name', () async {
    when(
      () => repository.updateDisplayName(any()),
    ).thenAnswer((_) async => user);

    final result = await updateDisplayName('  Nour ');

    expect(result, user);
    verify(() => repository.updateDisplayName('Nour')).called(1);
  });

  test('throws the repository failure', () async {
    when(
      () => repository.updateDisplayName(any()),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => updateDisplayName('Nour'), throwsA(isA<NetworkFailure>()));
  });

  test('throws ValidationFailure for a 1-character name', () async {
    await expectLater(
      () => updateDisplayName('N'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.updateDisplayName(any()));
  });
}
