import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockNotesRepository repository;
  late WatchNotes watchNotes;
  const note = Note(id: 'n1', subjectId: 's1', title: 'TCP', content: '');

  setUp(() {
    repository = MockNotesRepository();
    watchNotes = WatchNotes(repository);
  });

  test('emits the notes of the subject', () {
    when(
      () => repository.watchNotes('s1'),
    ).thenAnswer((_) => Stream.value([note]));

    expect(watchNotes('s1'), emits([note]));
  });

  test('forwards stream failures', () {
    when(() => repository.watchNotes('s1')).thenAnswer(
      (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
    );

    expect(watchNotes('s1'), emitsError(isA<NetworkFailure>()));
  });
}
