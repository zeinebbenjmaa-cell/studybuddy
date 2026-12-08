import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/data/study_ai_parser.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';

Map<String, Object> question(int i, {List<String>? options, int? correct}) => {
      'question': 'Q$i',
      'options': options ?? ['A', 'B', 'C', 'D'],
      'correctIndex': correct ?? i % 4,
      'explanation': 'E$i',
    };

String quizJson(List<Map<String, Object>> questions) =>
    jsonEncode({'questions': questions});

void main() {
  group('parseQuiz', () {
    test('turns valid JSON into 5 questions', () {
      final result = StudyAiParser.parseQuiz(
        quizJson([for (var i = 0; i < 5; i++) question(i)]),
      );

      expect(result, hasLength(5));
      expect(
        result.first,
        const QuizQuestion(
          question: 'Q0',
          options: ['A', 'B', 'C', 'D'],
          correctIndex: 0,
          explanation: 'E0',
        ),
      );
    });

    test('throws AiFailure for invalid JSON or an empty answer', () {
      expect(() => StudyAiParser.parseQuiz('{not json'),
          throwsA(isA<AiFailure>()));
      expect(() => StudyAiParser.parseQuiz(null), throwsA(isA<AiFailure>()));
    });

    test('throws AiFailure when there are not exactly 5 questions', () {
      expect(
        () => StudyAiParser.parseQuiz(
          quizJson([for (var i = 0; i < 4; i++) question(i)]),
        ),
        throwsA(isA<AiFailure>()),
      );
    });

    test('throws AiFailure when a question does not have 4 options', () {
      expect(
        () => StudyAiParser.parseQuiz(
          quizJson([
            for (var i = 0; i < 4; i++) question(i),
            question(4, options: ['A', 'B', 'C']),
          ]),
        ),
        throwsA(isA<AiFailure>()),
      );
    });

    test('throws AiFailure when correctIndex is outside 0 to 3', () {
      expect(
        () => StudyAiParser.parseQuiz(
          quizJson([
            for (var i = 0; i < 4; i++) question(i),
            question(4, correct: 4),
          ]),
        ),
        throwsA(isA<AiFailure>()),
      );
    });
  });

  group('parseFlashcards', () {
    String cardsJson(int count) => jsonEncode({
          'cards': [
            for (var i = 0; i < count; i++) {'front': 'F$i', 'back': 'B$i'},
          ],
        });

    test('turns valid JSON into 8 cards', () {
      final cards = StudyAiParser.parseFlashcards(cardsJson(8));

      expect(cards, hasLength(8));
      expect(cards.last, const Flashcard(front: 'F7', back: 'B7'));
    });

    test('throws AiFailure when there are not exactly 8 cards', () {
      expect(
        () => StudyAiParser.parseFlashcards(cardsJson(7)),
        throwsA(isA<AiFailure>()),
      );
    });
  });

  group('parseSummary', () {
    String summaryJson(int count) => jsonEncode({
          'points': [for (var i = 0; i < count; i++) 'Point $i'],
        });

    test('turns 3 to 6 points into bullet lines', () {
      expect(
        StudyAiParser.parseSummary(summaryJson(3)),
        '• Point 0\n• Point 1\n• Point 2',
      );
      expect(
          StudyAiParser.parseSummary(summaryJson(6)).split('\n'), hasLength(6));
    });

    test('throws AiFailure for fewer than 3 or more than 6 points', () {
      expect(
        () => StudyAiParser.parseSummary(summaryJson(2)),
        throwsA(isA<AiFailure>()),
      );
      expect(
        () => StudyAiParser.parseSummary(summaryJson(7)),
        throwsA(isA<AiFailure>()),
      );
    });
  });
}
