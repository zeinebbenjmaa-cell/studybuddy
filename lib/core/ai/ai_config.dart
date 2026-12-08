/// AI settings shared by the study tools (F3).
///
/// The model name lives here and nowhere else (see AGENTS.md § 6).
abstract final class AiConfig {
  /// Gemini model used by Firebase AI Logic.
  // TODO(developer): set the model name after checking the Firebase AI Logic
  // "models" page. Never copy it from memory or from a skill example.
  static const String model = '';

  /// Minimum note length (characters) before AI tools are enabled.
  static const int minNoteLength = 200;

  /// Number of questions in a generated quiz.
  static const int quizSize = 5;

  /// Number of cards in a generated flashcard deck.
  static const int flashcardCount = 8;
}
