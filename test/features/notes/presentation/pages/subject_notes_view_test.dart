import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/notes/domain/entities/note.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/notes/presentation/pages/subject_notes_view.dart';

import '../../../../helpers/cubit_mocks.dart';

void main() {
  late MockNotesCubit cubit;

  setUp(() {
    cubit = MockNotesCubit();
    when(() => cubit.watch(any())).thenAnswer((_) async {});
  });

  Future<void> pumpView(WidgetTester tester, NotesState state) {
    when(() => cubit.state).thenReturn(state);
    return tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<NotesCubit>.value(
          value: cubit,
          child:
              const SubjectNotesView(subjectId: 's1', subjectName: 'Networks'),
        ),
      ),
    );
  }

  testWidgets('shows the subject name and a progress indicator while loading', (
    tester,
  ) async {
    await pumpView(tester, const NotesState(status: NotesStatus.loading));

    expect(find.text('Networks'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the New note button when there are no notes', (
    tester,
  ) async {
    await pumpView(tester, const NotesState(status: NotesStatus.success));

    expect(find.widgetWithText(FilledButton, 'New note'), findsOneWidget);
  });

  testWidgets('shows the error and retries', (tester) async {
    await pumpView(
      tester,
      const NotesState(
        status: NotesStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    );

    await tester.tap(find.text('Retry'));

    expect(find.text('No connection. Try again.'), findsOneWidget);
    verify(() => cubit.watch('s1')).called(1);
  });

  testWidgets('shows each note with title, 2 lines of content and date', (
    tester,
  ) async {
    await pumpView(
      tester,
      NotesState(
        status: NotesStatus.success,
        notes: [
          Note(
            id: 'n1',
            subjectId: 's1',
            title: 'TCP',
            content: 'line 1\nline 2\nline 3',
            updatedAt: DateTime(2026, 3, 9),
          ),
        ],
      ),
    );

    expect(find.text('TCP'), findsOneWidget);
    expect(find.text('line 1\nline 2'), findsOneWidget);
    expect(find.textContaining('09/03/2026'), findsOneWidget);
  });
}
