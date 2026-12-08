import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/chunky.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';
import 'generate_prompt.dart';
import 'generating_view.dart';
import 'quiz_question_view.dart';

class QuizTab extends StatelessWidget {
  const QuizTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuizCubit>();
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) => switch (state.status) {
        QuizStatus.idle => GeneratePrompt(
            icon: Icons.extension_rounded,
            label: 'Generate quiz',
            noteContent: note.content,
            onGenerate: () => cubit.generate(note),
          ),
        QuizStatus.loading => const GeneratingView(),
        QuizStatus.failure => ErrorRetryView(
            message: state.errorMessage ?? '',
            onRetry: () => cubit.generate(note),
          ),
        QuizStatus.inProgress => QuizQuestionView(
            state: state,
            onAnswer: cubit.answer,
            onNext: cubit.next,
          ),
        QuizStatus.finished => _QuizScore(
            score: state.score,
            total: state.questions.length,
            onRetrySame: cubit.retrySame,
            onNewQuiz: () => cubit.generate(note),
          ),
      },
    );
  }
}

class _QuizScore extends StatelessWidget {
  const _QuizScore({
    required this.score,
    required this.total,
    required this.onRetrySame,
    required this.onNewQuiz,
  });

  final int score;
  final int total;
  final VoidCallback onRetrySame;
  final VoidCallback onNewQuiz;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final ratio = total == 0 ? 0 : score / total;
    final cheer = ratio == 1
        ? 'Perfect score!'
        : ratio >= 0.6
            ? 'Nice work!'
            : 'Keep practicing, you got this!';
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$score / $total',
                    style: textTheme.headlineLarge
                        ?.copyWith(color: colors.onPrimaryContainer),
                  ),
                  Text(
                    'Your score',
                    style: TextStyle(color: colors.onPrimaryContainer),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(cheer, style: textTheme.titleLarge),
            const SizedBox(height: 24),
            Chunky(
              enabled: true,
              child: FilledButton(
                onPressed: onRetrySame,
                child: const Text('Retry same quiz'),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: onNewQuiz,
              child: const Text('New quiz'),
            ),
          ],
        ),
      ),
    );
  }
}
