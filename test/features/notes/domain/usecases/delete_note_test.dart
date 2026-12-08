import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockNotesRepository repository;
  late DeleteNote deleteNote;

  setUp(() {
    repository = MockNotesRepository();
    deleteNote = DeleteNote(repository);
  });

  test('deletes the note', () async {
    when(
      () => repository.deleteNote(subjectId: 's1', noteId: 'n1'),
    ).thenAnswer((_) async {});

    await deleteNote(subjectId: 's1', noteId: 'n1');

    verify(() => repository.deleteNote(subjectId: 's1', noteId: 'n1'))
        .called(1);
  });

  test('throws the repository failure', () async {
    when(
      () => repository.deleteNote(subjectId: 's1', noteId: 'n1'),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      () => deleteNote(subjectId: 's1', noteId: 'n1'),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
