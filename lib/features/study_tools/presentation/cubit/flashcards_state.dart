import 'package:equatable/equatable.dart';

import '../../domain/entities/flashcard.dart';

enum FlashcardsStatus { idle, loading, success, failure }

class FlashcardsState extends Equatable {
  const FlashcardsState({
    this.status = FlashcardsStatus.idle,
    this.cards = const [],
    this.errorMessage,
  });

  final FlashcardsStatus status;
  final List<Flashcard> cards;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, cards, errorMessage];
}
