import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetNote getNote;
  late MockCreateNote createNote;
  late MockUpdateNote updateNote;
  late MockDeleteNote deleteNote;
  const note = Note(id: 'n1', subjectId: 's1', title: 'TCP', content: 'x');
  const editing = NoteEditorState(status: NoteEditorStatus.editing, note: note);

  setUp(() {
    getNote = MockGetNote();
    createNote = MockCreateNote();
    updateNote = MockUpdateNote();
    deleteNote = MockDeleteNote();
  });

  NoteEditorCubit buildCubit() =>
      NoteEditorCubit(getNote, createNote, updateNote, deleteNote);

  When<Future<void>> stubCreate() => when(
        () => createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      );

  When<Future<void>> stubUpdate() => when(
        () => updateNote(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      );

  group('load', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [editing] with no note for a new note',
      build: buildCubit,
      act: (cubit) => cubit.load(subjectId: 's1'),
      expect: () => const [NoteEditorState(status: NoteEditorStatus.editing)],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [loading, editing] with the existing note',
      setUp: () => when(
        () => getNote(subjectId: 's1', noteId: 'n1'),
      ).thenAnswer((_) async => note),
      build: buildCubit,
      act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.loading),
        editing,
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [loading, notFound] when the note was deleted',
      setUp: () => when(
        () => getNote(subjectId: 's1', noteId: 'n1'),
      ).thenThrow(const NotFoundFailure('This note was deleted')),
      build: buildCubit,
      act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.loading),
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: 'This note was deleted',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [loading, loadFailure] on another failure',
      setUp: () => when(
        () => getNote(subjectId: 's1', noteId: 'n1'),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: buildCubit,
      act: (cubit) => cubit.load(subjectId: 's1', noteId: 'n1'),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.loading),
        NoteEditorState(
          status: NoteEditorStatus.loadFailure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });

  group('save', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'creates a new note and emits [saving, saved]',
      setUp: () => stubCreate().thenAnswer((_) async {}),
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(subjectId: 's1');
        await cubit.save(title: 'TCP', content: 'x');
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving),
        NoteEditorState(status: NoteEditorStatus.saved),
      ],
      verify: (_) => verify(
        () => createNote(subjectId: 's1', title: 'TCP', content: 'x'),
      ).called(1),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'updates an existing note and emits [saving, saved]',
      setUp: () {
        when(
          () => getNote(subjectId: 's1', noteId: 'n1'),
        ).thenAnswer((_) async => note);
        stubUpdate().thenAnswer((_) async {});
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(subjectId: 's1', noteId: 'n1');
        await cubit.save(title: 'UDP', content: 'y');
      },
      skip: 2,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving, note: note),
        NoteEditorState(status: NoteEditorStatus.saved, note: note),
      ],
      verify: (_) => verify(
        () => updateNote(
          subjectId: 's1',
          noteId: 'n1',
          title: 'UDP',
          content: 'y',
        ),
      ).called(1),
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, failure] on a validation failure',
      setUp: () => stubCreate().thenThrow(
        const ValidationFailure('Title must be 1 to 80 characters'),
      ),
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(subjectId: 's1');
        await cubit.save(title: '', content: '');
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving),
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'Title must be 1 to 80 characters',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, failure] on a repository failure',
      setUp: () => stubCreate().thenThrow(
        const NetworkFailure('Something went wrong. Try again.'),
      ),
      build: buildCubit,
      act: (cubit) async {
        await cubit.load(subjectId: 's1');
        await cubit.save(title: 'TCP', content: '');
      },
      skip: 1,
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving),
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'Something went wrong. Try again.',
        ),
      ],
    );
  });

  group('delete', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, deleted] when deleting succeeds',
      setUp: () => when(
        () => deleteNote(subjectId: 's1', noteId: 'n1'),
      ).thenAnswer((_) async {}),
      build: buildCubit,
      seed: () => editing,
      act: (cubit) => cubit.delete(),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving, note: note),
        NoteEditorState(status: NoteEditorStatus.deleted, note: note),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, failure] when deleting fails',
      setUp: () => when(
        () => deleteNote(subjectId: 's1', noteId: 'n1'),
      ).thenThrow(const NetworkFailure('No connection. Try again.')),
      build: buildCubit,
      seed: () => editing,
      act: (cubit) => cubit.delete(),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving, note: note),
        NoteEditorState(
          status: NoteEditorStatus.failure,
          note: note,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );
  });
}
