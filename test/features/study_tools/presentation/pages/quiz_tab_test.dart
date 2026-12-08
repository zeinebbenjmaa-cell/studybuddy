import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/quiz_tab.dart';

import '../../../../helpers/cubit_mocks.dart';
import '../../../../helpers/fixtures.dart';

void main() {
  late MockQuizCubit cubit;
  final started = QuizState(
    status: QuizStatus.inProgress,
    questions: fiveQuestions,
  );

  setUp(() {
    cubit = MockQuizCubit();
    when(() => cubit.generate(any())).thenAnswer((_) async {});
  });

  setUpAll(() => registerFallbackValue(longNote));

  Future<void> pumpTab(WidgetTester tester, QuizState state) {
    when(() => cubit.state).thenReturn(state);
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<QuizCubit>.value(
            value: cubit,
            child: QuizTab(note: longNote),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the question, its progress and 4 options', (tester) async {
    await pumpTab(tester, started);

    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('Question 0'), findsOneWidget);
    for (final option in ['A', 'B', 'C', 'D']) {
      expect(find.text(option), findsOneWidget);
    }
  });

  testWidgets('tapping an option answers it', (tester) async {
    await pumpTab(tester, started);

    await tester.tap(find.text('C'));

    verify(() => cubit.answer(2)).called(1);
  });

  testWidgets('after answering shows right/wrong and the explanation', (
    tester,
  ) async {
    await pumpTab(tester, started.copyWith(selectedIndex: 1, score: 0));

    expect(find.text('Wrong'), findsOneWidget);
    expect(find.text('Because 0'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('shows the score with Retry same quiz and New quiz', (
    tester,
  ) async {
    await pumpTab(
      tester,
      started.copyWith(status: QuizStatus.finished, score: 4),
    );

    expect(find.text('4 / 5'), findsOneWidget);
    expect(find.text('Retry same quiz'), findsOneWidget);
    expect(find.text('New quiz'), findsOneWidget);
  });

  testWidgets('shows the error with Retry', (tester) async {
    await pumpTab(
      tester,
      const QuizState(
        status: QuizStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    );

    await tester.tap(find.text('Retry'));

    verify(() => cubit.generate(longNote)).called(1);
  });
}
