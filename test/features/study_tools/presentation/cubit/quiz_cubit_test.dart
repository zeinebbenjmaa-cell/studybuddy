import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockGenerateQuiz generateQuiz;
  final started = QuizState(
    status: QuizStatus.inProgress,
    questions: fiveQuestions,
  );

  setUp(() => generateQuiz = MockGenerateQuiz());

  QuizCubit buildCubit() => QuizCubit(generateQuiz);

  blocTest<QuizCubit, QuizState>(
    'emits [loading, inProgress] with the questions',
    setUp: () => when(() => generateQuiz(longNote))
        .thenAnswer((_) async => fiveQuestions),
    build: buildCubit,
    act: (cubit) => cubit.generate(longNote),
    expect: () => [const QuizState(status: QuizStatus.loading), started],
  );

  blocTest<QuizCubit, QuizState>(
    'emits [loading, failure] when generation fails',
    setUp: () => when(
      () => generateQuiz(longNote),
    ).thenThrow(const AiFailure("AI couldn't generate this. Try again.")),
    build: buildCubit,
    act: (cubit) => cubit.generate(longNote),
    expect: () => const [
      QuizState(status: QuizStatus.loading),
      QuizState(
        status: QuizStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'a right answer adds a point, a wrong one does not',
    build: buildCubit,
    seed: () => started,
    act: (cubit) {
      cubit.answer(0); // question 0: correct option is 0
      cubit.next();
      cubit.answer(0); // question 1: correct option is 1
    },
    expect: () => [
      started.copyWith(selectedIndex: 0, score: 1),
      started.copyWith(currentIndex: 1, score: 1),
      started.copyWith(currentIndex: 1, selectedIndex: 0, score: 1),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'ignores a second answer to the same question',
    build: buildCubit,
    seed: () => started,
    act: (cubit) => cubit
      ..answer(0)
      ..answer(1),
    expect: () => [started.copyWith(selectedIndex: 0, score: 1)],
  );

  blocTest<QuizCubit, QuizState>(
    'finishes after the 5th question with the final score',
    build: buildCubit,
    seed: () => started,
    act: (cubit) {
      for (var i = 0; i < 5; i++) {
        cubit.answer(i == 4 ? 1 : i % 4); // last one wrong (correct is 0)
        cubit.next();
      }
    },
    skip: 9,
    expect: () => [
      isA<QuizState>()
          .having((s) => s.status, 'status', QuizStatus.finished)
          .having((s) => s.score, 'score', 4),
    ],
  );

  blocTest<QuizCubit, QuizState>(
    'retrySame restarts the same questions from zero',
    build: buildCubit,
    seed: () => started.copyWith(status: QuizStatus.finished, score: 3),
    act: (cubit) => cubit.retrySame(),
    expect: () => [started],
  );
}
