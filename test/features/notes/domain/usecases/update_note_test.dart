import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockNotesRepository repository;
  late UpdateNote updateNote;

  setUp(() {
    repository = MockNotesRepository();
    updateNote = UpdateNote(repository);
  });

  When<Future<void>> stubUpdate() => when(
        () => repository.updateNote(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      );

  test('updates the note with a trimmed title', () async {
    stubUpdate().thenAnswer((_) async {});

    await updateNote(
        subjectId: 's1', noteId: 'n1', title: ' UDP ', content: 'x');

    verify(
      () => repository.updateNote(
        subjectId: 's1',
        noteId: 'n1',
        title: 'UDP',
        content: 'x',
      ),
    );
  });

  test('throws the repository failure', () async {
    stubUpdate().thenThrow(const NotFoundFailure('This note was deleted'));

    expect(
      () =>
          updateNote(subjectId: 's1', noteId: 'n1', title: 'UDP', content: ''),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('rejects an 81-character title', () async {
    await expectLater(
      () => updateNote(
          subjectId: 's1', noteId: 'n1', title: 'a' * 81, content: ''),
      throwsA(isA<ValidationFailure>()),
    );
  });
}
