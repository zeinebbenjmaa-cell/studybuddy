import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockNotesRepository repository;
  late CreateNote createNote;

  setUp(() {
    repository = MockNotesRepository();
    createNote = CreateNote(repository);
  });

  When<Future<void>> stubCreate() => when(
        () => repository.createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      );

  test('creates the note with a trimmed title', () async {
    stubCreate().thenAnswer((_) async {});

    await createNote(subjectId: 's1', title: ' TCP ', content: 'Body');

    verify(
      () =>
          repository.createNote(subjectId: 's1', title: 'TCP', content: 'Body'),
    );
  });

  test('throws the repository failure', () async {
    stubCreate().thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      () => createNote(subjectId: 's1', title: 'TCP', content: ''),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('rejects an empty title or too-long content', () async {
    await expectLater(
      () => createNote(subjectId: 's1', title: ' ', content: ''),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      () => createNote(subjectId: 's1', title: 'TCP', content: 'a' * 20001),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.createNote(
        subjectId: any(named: 'subjectId'),
        title: any(named: 'title'),
        content: any(named: 'content'),
      ),
    );
  });
}
