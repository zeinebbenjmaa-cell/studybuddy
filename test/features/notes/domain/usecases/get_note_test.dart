import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockNotesRepository repository;
  late GetNote getNote;
  const note = Note(id: 'n1', subjectId: 's1', title: 'TCP', content: '');

  setUp(() {
    repository = MockNotesRepository();
    getNote = GetNote(repository);
  });

  test('returns the note', () async {
    when(
      () => repository.getNote(subjectId: 's1', noteId: 'n1'),
    ).thenAnswer((_) async => note);

    expect(await getNote(subjectId: 's1', noteId: 'n1'), note);
  });

  test('throws NotFoundFailure for a deleted note', () async {
    when(
      () => repository.getNote(subjectId: 's1', noteId: 'n1'),
    ).thenThrow(const NotFoundFailure('This note was deleted'));

    expect(
      () => getNote(subjectId: 's1', noteId: 'n1'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
