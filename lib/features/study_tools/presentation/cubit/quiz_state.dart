import 'package:equatable/equatable.dart';

import '../../domain/entities/quiz_question.dart';

enum QuizStatus { idle, loading, inProgress, finished, failure }

class QuizState extends Equatable {
  const QuizState({
    this.status = QuizStatus.idle,
    this.questions = const [],
    this.currentIndex = 0,
    this.selectedIndex,
    this.score = 0,
    this.errorMessage,
  });

  final QuizStatus status;
  final List<QuizQuestion> questions;
  final int currentIndex;

  /// The option chosen for the current question, or null before answering.
  final int? selectedIndex;
  final int score;
  final String? errorMessage;

  QuizQuestion get current => questions[currentIndex];

  QuizState copyWith({
    QuizStatus? status,
    int? currentIndex,
    int? selectedIndex,
    int? score,
  }) =>
      QuizState(
        status: status ?? this.status,
        questions: questions,
        currentIndex: currentIndex ?? this.currentIndex,
        selectedIndex: selectedIndex ?? this.selectedIndex,
        score: score ?? this.score,
      );

  @override
  List<Object?> get props => [
        status,
        questions,
        currentIndex,
        selectedIndex,
        score,
        errorMessage,
      ];
}
