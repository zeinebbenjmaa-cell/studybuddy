import '../../../core/ai/ai_config.dart';

/// Prompts sent to the model. They take only a note's title and content:
/// nothing else about the note or the user is ever sent (F3 AC12).
abstract final class StudyPrompts {
  static const String _language =
      'Write your answer in the same language as the note.';

  static String summary({required String title, required String content}) => '''
Summarize this student's note in 3 to 6 short bullet points covering its key ideas.
$_language
Return JSON: {"points": ["...", "..."]}.

${_note(title, content)}''';

  static String quiz({required String title, required String content}) => '''
Write a multiple-choice quiz of exactly ${AiConfig.quizSize} questions that tests understanding of this student's note.
Each question has exactly 4 options and exactly 1 correct answer. "correctIndex" is the 0-based index of the correct option. "explanation" is one sentence saying why it is correct.
$_language
Return JSON: {"questions": [{"question": "...", "options": ["...", "...", "...", "..."], "correctIndex": 0, "explanation": "..."}]}.

${_note(title, content)}''';

  static String flashcards({required String title, required String content}) =>
      '''
Write exactly ${AiConfig.flashcardCount} flashcards to memorize this student's note.
"front" is a question or a term. "back" is the answer, at most 30 words.
$_language
Return JSON: {"cards": [{"front": "...", "back": "..."}]}.

${_note(title, content)}''';

  static String _note(String title, String content) =>
      'Note title: $title\nNote content:\n$content';
}
