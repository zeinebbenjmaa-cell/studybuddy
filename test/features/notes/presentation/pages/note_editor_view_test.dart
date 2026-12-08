import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/note_editor_view.dart';

import '../../../../helpers/cubit_mocks.dart';

void main() {
  late MockNoteEditorCubit cubit;
  const note = Note(id: 'n1', subjectId: 's1', title: 'TCP', content: 'Body');

  setUp(() {
    cubit = MockNoteEditorCubit();
    when(
      () => cubit.load(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});
  });

  Widget view() => BlocProvider<NoteEditorCubit>.value(
        value: cubit,
        child: const NoteEditorView(subjectId: 's1', noteId: 'n1'),
      );

  Future<void> pumpView(WidgetTester tester, NoteEditorState state) {
    when(() => cubit.state).thenReturn(state);
    return tester.pumpWidget(MaterialApp(home: view()));
  }

  testWidgets('shows a progress indicator while loading', (tester) async {
    await pumpView(
      tester,
      const NoteEditorState(status: NoteEditorStatus.loading),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the error and retries loading', (tester) async {
    await pumpView(
      tester,
      const NoteEditorState(
        status: NoteEditorStatus.loadFailure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await tester.tap(find.text('Retry'));

    expect(find.text('No connection. Try again.'), findsOneWidget);
    verify(() => cubit.load(subjectId: 's1', noteId: 'n1')).called(1);
  });

  testWidgets('shows the note with a live counter and Study and Delete', (
    tester,
  ) async {
    await pumpView(
      tester,
      const NoteEditorState(status: NoteEditorStatus.editing, note: note),
    );

    expect(find.text('TCP'), findsOneWidget);
    expect(find.text('4/20000'), findsOneWidget);
    expect(find.byTooltip('Study'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsOneWidget);
  });

  testWidgets('hides Study and Delete for a new note', (tester) async {
    await pumpView(
      tester,
      const NoteEditorState(status: NoteEditorStatus.editing),
    );

    expect(find.byTooltip('Study'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);
  });

  testWidgets('asks "Discard changes?" when leaving with unsaved changes', (
    tester,
  ) async {
    when(
      () => cubit.state,
    ).thenReturn(
        const NoteEditorState(status: NoteEditorStatus.editing, note: note));
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => view())),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'TCP'), 'UDP');
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
  });
}
