import 'package:flutter/material.dart';

import '../cubit/quiz_state.dart';

/// One question with its 4 options; after answering, right/wrong, the
/// explanation and Next.
class QuizQuestionView extends StatelessWidget {
  const QuizQuestionView({
    super.key,
    required this.state,
    required this.onAnswer,
    required this.onNext,
  });

  final QuizState state;
  final ValueChanged<int> onAnswer;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final question = state.current;
    final selected = state.selectedIndex;
    final textTheme = Theme.of(context).textTheme;
    final isLast = state.currentIndex == state.questions.length - 1;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '${state.currentIndex + 1} / ${state.questions.length}',
          style: textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Text(question.question, style: textTheme.titleMedium),
        const SizedBox(height: 16),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _OptionButton(
              label: question.options[i],
              result: selected == null
                  ? null
                  : i == question.correctIndex
                      ? true
                      : i == selected
                          ? false
                          : null,
              onPressed: selected == null ? () => onAnswer(i) : null,
            ),
          ),
        if (selected != null) ...[
          const SizedBox(height: 8),
          Text(
            selected == question.correctIndex ? 'Right!' : 'Wrong',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(question.explanation),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onNext,
            child: Text(isLast ? 'See my score' : 'Next'),
          ),
        ],
      ],
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.result,
    required this.onPressed,
  });

  final String label;

  /// true: the correct option; false: the wrong option chosen; null: neutral.
  final bool? result;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = switch (result) {
      true => Colors.green.withValues(alpha: 0.2),
      false => colors.errorContainer,
      null => null,
    };
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: background,
        disabledForegroundColor: colors.onSurface,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.all(16),
      ),
      child: Text(label),
    );
  }
}
