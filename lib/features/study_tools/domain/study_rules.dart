import '../../../core/ai/ai_config.dart';
import '../../notes/domain/entities/note.dart';

/// Rules for the AI study tools (F3).
abstract final class StudyRules {
  /// AI tools need a note of at least [AiConfig.minNoteLength] characters.
  static bool canUseAi(String content) =>
      content.length >= AiConfig.minNoteLength;

  /// True when the note was edited after its summary was generated (AC5).
  static bool isSummaryOutdated(Note note) {
    final updatedAt = note.updatedAt;
    final summaryUpdatedAt = note.summaryUpdatedAt;
    if (updatedAt == null || summaryUpdatedAt == null) return false;
    return updatedAt.isAfter(summaryUpdatedAt);
  }

  static const String tooShortMessage =
      'Write at least ${AiConfig.minNoteLength} characters to use AI tools';
}
