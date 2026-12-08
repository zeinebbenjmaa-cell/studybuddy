import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/subject_rules.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSubjectsRepository repository;
  late CreateSubject createSubject;
  final color = SubjectRules.palette.first;

  setUp(() {
    repository = MockSubjectsRepository();
    createSubject = CreateSubject(repository);
  });

  test('creates the subject with a trimmed name', () async {
    when(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenAnswer((_) async {});

    await createSubject(name: '  Networks ', colorValue: color);

    verify(() => repository.createSubject(name: 'Networks', colorValue: color));
  });

  test('throws the repository failure', () async {
    when(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      () => createSubject(name: 'Networks', colorValue: color),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('rejects an empty name or a color outside the palette', () async {
    await expectLater(
      () => createSubject(name: ' ', colorValue: color),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      () => createSubject(name: 'Networks', colorValue: 0xFF000000),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    );
  });
}
