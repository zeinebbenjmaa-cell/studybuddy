import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/flashcards_state.dart';
import 'flashcard_deck.dart';
import 'generate_prompt.dart';
import 'generating_view.dart';

class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FlashcardsCubit>();
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) => switch (state.status) {
        FlashcardsStatus.idle => GeneratePrompt(
            icon: Icons.style_outlined,
            label: 'Generate flashcards',
            noteContent: note.content,
            onGenerate: () => cubit.generate(note),
          ),
        FlashcardsStatus.loading => const GeneratingView(),
        FlashcardsStatus.failure => ErrorRetryView(
            message: state.errorMessage ?? '',
            onRetry: () => cubit.generate(note),
          ),
        // A new key gives a regenerated deck a fresh first page.
        FlashcardsStatus.success => FlashcardDeck(
            key: ObjectKey(state.cards),
            cards: state.cards,
          ),
      },
    );
  }
}
