import 'dart:convert';

import '../../../core/ai/ai_config.dart';
import '../../../core/error/failure.dart';
import '../domain/entities/flashcard.dart';
import '../domain/entities/quiz_question.dart';

/// Validates the model's JSON answers. Anything unexpected becomes an
/// [AiFailure]: the app never shows a partial quiz and never crashes.
abstract final class StudyAiParser {
  static const String invalidAnswer = "AI couldn't generate this. Try again.";

  static const int _minSummaryPoints = 3;
  static const int _maxSummaryPoints = 6;
  static const int _optionCount = 4;

  /// `{"points": [...]}` with 3 to 6 points → one `• point` per line.
  static String parseSummary(String? text) {
    final points = _list(_decode(text)['points']).map(_text).toList();
    if (points.length < _minSummaryPoints ||
        points.length > _maxSummaryPoints) {
      throw const AiFailure(invalidAnswer);
    }
    return points.map((point) => '• $point').join('\n');
  }

  /// `{"questions": [...]}` with exactly [AiConfig.quizSize] questions.
  static List<QuizQuestion> parseQuiz(String? text) {
    final questions = _list(_decode(text)['questions']).map(_question).toList();
    if (questions.length != AiConfig.quizSize) {
      throw const AiFailure(invalidAnswer);
    }
    return questions;
  }

  /// `{"cards": [...]}` with exactly [AiConfig.flashcardCount] cards.
  static List<Flashcard> parseFlashcards(String? text) {
    final cards = _list(_decode(text)['cards']).map(_card).toList();
    if (cards.length != AiConfig.flashcardCount) {
      throw const AiFailure(invalidAnswer);
    }
    return cards;
  }

  static QuizQuestion _question(Object? value) {
    final map = _map(value);
    final options = _list(map['options']).map(_text).toList();
    final correctIndex = map['correctIndex'];
    if (options.length != _optionCount ||
        correctIndex is! int ||
        correctIndex < 0 ||
        correctIndex >= _optionCount) {
      throw const AiFailure(invalidAnswer);
    }
    return QuizQuestion(
      question: _text(map['question']),
      options: options,
      correctIndex: correctIndex,
      explanation: _text(map['explanation']),
    );
  }

  static Flashcard _card(Object? value) {
    final map = _map(value);
    return Flashcard(front: _text(map['front']), back: _text(map['back']));
  }

  static Map<String, Object?> _decode(String? text) {
    if (text == null) throw const AiFailure(invalidAnswer);
    try {
      return _map(jsonDecode(text));
    } on FormatException {
      throw const AiFailure(invalidAnswer);
    }
  }

  static Map<String, Object?> _map(Object? value) {
    if (value is! Map<String, Object?>) throw const AiFailure(invalidAnswer);
    return value;
  }

  static List<Object?> _list(Object? value) {
    if (value is! List<Object?>) throw const AiFailure(invalidAnswer);
    return value;
  }

  static String _text(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      throw const AiFailure(invalidAnswer);
    }
    return value.trim();
  }
}
