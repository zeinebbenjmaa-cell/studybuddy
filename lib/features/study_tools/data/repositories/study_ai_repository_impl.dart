import 'package:firebase_ai/firebase_ai.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/study_ai_repository.dart';
import '../study_ai_parser.dart';
import '../study_prompts.dart';

/// Gemini through Firebase AI Logic, with structured (JSON) output.
class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl(this._ai);

  final FirebaseAI _ai;

  static final Schema _summarySchema = Schema.object(
    properties: {'points': Schema.array(items: Schema.string())},
  );

  static final Schema _quizSchema = Schema.object(
    properties: {
      'questions': Schema.array(
        items: Schema.object(
          properties: {
            'question': Schema.string(),
            'options': Schema.array(items: Schema.string()),
            'correctIndex': Schema.integer(),
            'explanation': Schema.string(),
          },
        ),
      ),
    },
  );

  static final Schema _flashcardsSchema = Schema.object(
    properties: {
      'cards': Schema.array(
        items: Schema.object(
          properties: {'front': Schema.string(), 'back': Schema.string()},
        ),
      ),
    },
  );

  @override
  Future<String> summarize(Note note) async => StudyAiParser.parseSummary(
        await _generate(
          _summarySchema,
          StudyPrompts.summary(title: note.title, content: note.content),
        ),
      );

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) async =>
      StudyAiParser.parseQuiz(
        await _generate(
          _quizSchema,
          StudyPrompts.quiz(title: note.title, content: note.content),
        ),
      );

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) async =>
      StudyAiParser.parseFlashcards(
        await _generate(
          _flashcardsSchema,
          StudyPrompts.flashcards(title: note.title, content: note.content),
        ),
      );

  /// Sends [prompt] and returns the model's JSON text.
  Future<String?> _generate(Schema schema, String prompt) async {
    if (AiConfig.model.isEmpty) {
      throw const AiFailure("AI isn't set up yet. Try again later.");
    }
    final model = _ai.generativeModel(
      model: AiConfig.model,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: schema,
      ),
    );
    try {
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text;
    } catch (error) {
      // Every error, expected or not, becomes an AiFailure so the tab
      // shows Retry instead of staying on loading (F3 AC11).
      throw failureFor(error);
    }
  }

  /// The user-facing failure for an error thrown while calling the model.
  static AiFailure failureFor(Object error) => switch (error) {
        QuotaExceeded() ||
        ServerException() =>
          const AiFailure('AI is busy right now. Try again later.'),
        _ => const AiFailure(StudyAiParser.invalidAnswer),
      };
}
