import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/quiz_question.dart';
import '../repositories/study_ai_repository.dart';
import '../study_rules.dart';

class GenerateQuiz {
  const GenerateQuiz(this._ai);

  final StudyAiRepository _ai;

  Future<List<QuizQuestion>> call(Note note) async {
    if (!StudyRules.canUseAi(note.content)) {
      throw const ValidationFailure(StudyRules.tooShortMessage);
    }
    return _ai.generateQuiz(note);
  }
}
