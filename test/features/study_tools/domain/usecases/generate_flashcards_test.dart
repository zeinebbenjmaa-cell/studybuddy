import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockStudyAiRepository ai;
  late GenerateFlashcards generateFlashcards;

  setUp(() {
    ai = MockStudyAiRepository();
    generateFlashcards = GenerateFlashcards(ai);
  });

  test('returns the generated cards', () async {
    when(
      () => ai.generateFlashcards(longNote),
    ).thenAnswer((_) async => eightCards);

    expect(await generateFlashcards(longNote), eightCards);
  });

  test('throws AiFailure when generation fails', () async {
    when(
      () => ai.generateFlashcards(longNote),
    ).thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    expect(() => generateFlashcards(longNote), throwsA(isA<AiFailure>()));
  });

  test('rejects a note shorter than 200 characters', () async {
    await expectLater(
      () => generateFlashcards(shortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => ai.generateFlashcards(shortNote));
  });
}
