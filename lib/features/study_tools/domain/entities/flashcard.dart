import 'package:equatable/equatable.dart';

class Flashcard extends Equatable {
  const Flashcard({required this.front, required this.back});

  /// A question or a term.
  final String front;

  /// The answer.
  final String back;

  @override
  List<Object?> get props => [front, back];
}
