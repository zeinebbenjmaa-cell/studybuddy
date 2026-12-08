import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockStudyAiRepository ai;
  late GenerateQuiz generateQuiz;

  setUp(() {
    ai = MockStudyAiRepository();
    generateQuiz = GenerateQuiz(ai);
  });

  test('returns the generated questions', () async {
    when(() => ai.generateQuiz(longNote))
        .thenAnswer((_) async => fiveQuestions);

    expect(await generateQuiz(longNote), fiveQuestions);
  });

  test('throws AiFailure when generation fails', () async {
    when(
      () => ai.generateQuiz(longNote),
    ).thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    expect(() => generateQuiz(longNote), throwsA(isA<AiFailure>()));
  });

  test('rejects a note shorter than 200 characters', () async {
    await expectLater(
      () => generateQuiz(shortNote),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => ai.generateQuiz(shortNote));
  });
}
