import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockWatchNotes watchNotes;
  const note = Note(id: 'n1', subjectId: 's1', title: 'TCP', content: '');

  setUp(() => watchNotes = MockWatchNotes());

  blocTest<NotesCubit, NotesState>(
    'emits [loading, success] with the streamed notes',
    setUp: () =>
        when(() => watchNotes('s1')).thenAnswer((_) => Stream.value([note])),
    build: () => NotesCubit(watchNotes),
    act: (cubit) => cubit.watch('s1'),
    expect: () => const [
      NotesState(status: NotesStatus.loading),
      NotesState(status: NotesStatus.success, notes: [note]),
    ],
  );

  blocTest<NotesCubit, NotesState>(
    'emits [loading, failure] when the stream fails',
    setUp: () => when(() => watchNotes('s1')).thenAnswer(
      (_) => Stream.error(const NetworkFailure('No connection. Try again.')),
    ),
    build: () => NotesCubit(watchNotes),
    act: (cubit) => cubit.watch('s1'),
    expect: () => const [
      NotesState(status: NotesStatus.loading),
      NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
