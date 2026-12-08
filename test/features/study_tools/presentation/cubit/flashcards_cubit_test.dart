import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockGenerateFlashcards generateFlashcards;

  setUp(() => generateFlashcards = MockGenerateFlashcards());

  blocTest<FlashcardsCubit, FlashcardsState>(
    'emits [loading, success] with the cards',
    setUp: () => when(
      () => generateFlashcards(longNote),
    ).thenAnswer((_) async => eightCards),
    build: () => FlashcardsCubit(generateFlashcards),
    act: (cubit) => cubit.generate(longNote),
    expect: () => [
      const FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(status: FlashcardsStatus.success, cards: eightCards),
    ],
  );

  blocTest<FlashcardsCubit, FlashcardsState>(
    'emits [loading, failure] when generation fails',
    setUp: () => when(
      () => generateFlashcards(longNote),
    ).thenThrow(const AiFailure('AI is busy right now. Try again later.')),
    build: () => FlashcardsCubit(generateFlashcards),
    act: (cubit) => cubit.generate(longNote),
    expect: () => const [
      FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(
        status: FlashcardsStatus.failure,
        errorMessage: 'AI is busy right now. Try again later.',
      ),
    ],
  );
}
