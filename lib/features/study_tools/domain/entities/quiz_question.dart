import 'package:equatable/equatable.dart';

class QuizQuestion extends Equatable {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;

  /// Exactly 4 options.
  final List<String> options;

  /// Index of the correct option, 0 to 3.
  final int correctIndex;

  /// One sentence shown after answering.
  final String explanation;

  @override
  List<Object?> get props => [question, options, correctIndex, explanation];
}
