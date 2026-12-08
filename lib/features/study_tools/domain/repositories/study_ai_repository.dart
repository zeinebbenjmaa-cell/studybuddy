import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../entities/quiz_question.dart';

/// Generates study material from a note. Only the note's title and content
/// are sent to the model. Implementations throw `AiFailure` on any error.
abstract interface class StudyAiRepository {
  /// 3 to 6 points, one `• point` per line.
  Future<String> summarize(Note note);

  /// Exactly 5 questions with 4 options each.
  Future<List<QuizQuestion>> generateQuiz(Note note);

  /// Exactly 8 cards.
  Future<List<Flashcard>> generateFlashcards(Note note);
}
