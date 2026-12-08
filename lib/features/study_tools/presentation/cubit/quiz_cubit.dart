import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/generate_quiz.dart';
import 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this._generateQuiz) : super(const QuizState());

  final GenerateQuiz _generateQuiz;

  /// Generates a new quiz (also used by *New quiz*).
  Future<void> generate(Note note) async {
    emit(const QuizState(status: QuizStatus.loading));
    try {
      final questions = await _generateQuiz(note);
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.inProgress, questions: questions));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.failure, errorMessage: f.message));
    }
  }

  /// Answers the current question once.
  void answer(int optionIndex) {
    if (state.status != QuizStatus.inProgress || state.selectedIndex != null) {
      return;
    }
    final correct = optionIndex == state.current.correctIndex;
    emit(
      state.copyWith(
        selectedIndex: optionIndex,
        score: state.score + (correct ? 1 : 0),
      ),
    );
  }

  /// Moves to the next question, or to the score after the last one.
  void next() {
    if (state.selectedIndex == null) return;
    final isLast = state.currentIndex == state.questions.length - 1;
    emit(
      QuizState(
        status: isLast ? QuizStatus.finished : QuizStatus.inProgress,
        questions: state.questions,
        currentIndex: isLast ? state.currentIndex : state.currentIndex + 1,
        score: state.score,
      ),
    );
  }

  /// Restarts the same questions (*Retry same quiz*).
  void retrySame() => emit(
      QuizState(status: QuizStatus.inProgress, questions: state.questions));
}
