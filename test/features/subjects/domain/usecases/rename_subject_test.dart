import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSubjectsRepository repository;
  late RenameSubject renameSubject;

  setUp(() {
    repository = MockSubjectsRepository();
    renameSubject = RenameSubject(repository);
  });

  test('renames with a trimmed name', () async {
    when(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    ).thenAnswer((_) async {});

    await renameSubject(subjectId: 's1', name: ' Algebra ');

    verify(() => repository.renameSubject(subjectId: 's1', name: 'Algebra'));
  });

  test('throws the repository failure', () async {
    when(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      () => renameSubject(subjectId: 's1', name: 'Algebra'),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('rejects an empty name without calling the repository', () async {
    await expectLater(
      () => renameSubject(subjectId: 's1', name: ''),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    );
  });
}
