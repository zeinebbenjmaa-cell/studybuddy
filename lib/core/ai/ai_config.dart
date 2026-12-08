/// AI settings shared by the study tools (F3).
///
/// The model name lives here and nowhere else (see AGENTS.md § 6).
abstract final class AiConfig {
  /// Gemini model used by Firebase AI Logic.
  // Checked on 2026-12-08 at firebase.google.com/docs/ai-logic/models:
  // stable, no shutdown date, no billing required, supports JSON output.
  // Check that page again before changing it. Never copy it from memory.
  static const String model = 'gemini-3.5-flash-lite';

  /// Minimum note length (characters) before AI tools are enabled.
  static const int minNoteLength = 200;

  /// Number of questions in a generated quiz.
  static const int quizSize = 5;

  /// Number of cards in a generated flashcard deck.
  static const int flashcardCount = 8;
}
