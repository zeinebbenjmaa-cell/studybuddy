import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/pages/study_hub_view.dart';

import '../../../../helpers/cubit_mocks.dart';
import '../../../../helpers/fixtures.dart';

void main() {
  late MockStudyHubCubit hub;
  late MockSummaryCubit summary;
  late MockQuizCubit quiz;
  late MockFlashcardsCubit flashcards;

  setUp(() {
    hub = MockStudyHubCubit();
    summary = MockSummaryCubit();
    quiz = MockQuizCubit();
    flashcards = MockFlashcardsCubit();
    when(() => summary.state).thenReturn(
      const SummaryState(status: SummaryStatus.idle),
    );
    when(() => quiz.state).thenReturn(const QuizState());
    when(() => flashcards.state).thenReturn(const FlashcardsState());
    when(
      () => hub.load(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
      ),
    ).thenAnswer((_) async {});
  });

  Future<void> pumpView(WidgetTester tester, StudyHubState state) {
    when(() => hub.state).thenReturn(state);
    return tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<StudyHubCubit>.value(value: hub),
            BlocProvider<SummaryCubit>.value(value: summary),
            BlocProvider<QuizCubit>.value(value: quiz),
            BlocProvider<FlashcardsCubit>.value(value: flashcards),
          ],
          child: const StudyHubView(subjectId: 's1', noteId: 'n1'),
        ),
      ),
    );
  }

  testWidgets('shows a progress indicator while the note loads', (
    tester,
  ) async {
    await pumpView(tester, const StudyHubState(status: StudyHubStatus.loading));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the error and retries', (tester) async {
    await pumpView(
      tester,
      const StudyHubState(
        status: StudyHubStatus.failure,
        errorMessage: 'This note was deleted',
      ),
    );

    await tester.tap(find.text('Retry'));

    expect(find.text('This note was deleted'), findsOneWidget);
    verify(() => hub.load(subjectId: 's1', noteId: 'n1')).called(1);
  });

  testWidgets('shows the note title, 3 tabs and generates nothing', (
    tester,
  ) async {
    await pumpView(
      tester,
      StudyHubState(status: StudyHubStatus.success, note: longNote),
    );

    expect(find.text('TCP'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Summary'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Quiz'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Flashcards'), findsOneWidget);
    expect(find.text('Generate summary'), findsOneWidget);
    verifyZeroInteractions(quiz);
  });
}
