import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../repositories/study_ai_repository.dart';
import '../study_rules.dart';

class GenerateFlashcards {
  const GenerateFlashcards(this._ai);

  final StudyAiRepository _ai;

  Future<List<Flashcard>> call(Note note) async {
    if (!StudyRules.canUseAi(note.content)) {
      throw const ValidationFailure(StudyRules.tooShortMessage);
    }
    return _ai.generateFlashcards(note);
  }
}
