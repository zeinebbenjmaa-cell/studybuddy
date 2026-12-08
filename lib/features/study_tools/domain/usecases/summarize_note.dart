import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../../notes/domain/repositories/notes_repository.dart';
import '../repositories/study_ai_repository.dart';
import '../study_rules.dart';

/// Generates a summary of [Note] and saves it on the note.
class SummarizeNote {
  const SummarizeNote(this._ai, this._notes);

  final StudyAiRepository _ai;
  final NotesRepository _notes;

  Future<String> call(Note note) async {
    if (!StudyRules.canUseAi(note.content)) {
      throw const ValidationFailure(StudyRules.tooShortMessage);
    }
    final summary = await _ai.summarize(note);
    await _notes.updateSummary(
      subjectId: note.subjectId,
      noteId: note.id,
      summary: summary,
    );
    return summary;
  }
}
