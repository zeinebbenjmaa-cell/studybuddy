import 'package:flutter/material.dart';

import '../../../../core/widgets/chunky.dart';
import '../cubit/quiz_state.dart';
import 'tool_card.dart';

/// Shared green / red for right and wrong answers.
const _right = Color(0xFF1D9E75);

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
    final colors = Theme.of(context).colorScheme;
    final total = state.questions.length;
    final isLast = state.currentIndex == total - 1;
    final isRight = selected == question.correctIndex;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ToolCard(
          icon: Icons.quiz_outlined,
          title: 'Quiz',
          trailing: ToolChip('${state.currentIndex + 1} / $total'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (state.currentIndex + 1) / total,
                  minHeight: 8,
                  backgroundColor: colors.surfaceContainerHigh,
                ),
              ),
              const SizedBox(height: 20),
              Text(question.question, style: textTheme.titleLarge),
              const SizedBox(height: 18),
              for (var i = 0; i < question.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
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
            ],
          ),
        ),
        if (selected != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isRight
                  ? _right.withValues(alpha: 0.14)
                  : colors.errorContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRight ? 'Right!' : 'Wrong',
                  style: textTheme.titleMedium?.copyWith(
                    color: isRight ? _right : colors.onErrorContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(question.explanation),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Chunky(
            enabled: true,
            child: FilledButton(
              onPressed: onNext,
              child: Text(isLast ? 'See my score' : 'Next'),
            ),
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
    final (background, border, icon) = switch (result) {
      true => (_right.withValues(alpha: 0.14), _right, Icons.check_circle),
      false => (colors.errorContainer, colors.error, Icons.cancel),
      null => (colors.surfaceContainerLow, colors.outlineVariant, null),
    };
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        disabledForegroundColor: colors.onSurface,
        foregroundColor: colors.onSurface,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.all(16),
        side: BorderSide(color: border, width: 1.5),
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (icon != null)
            Icon(icon, color: result == true ? _right : colors.error),
        ],
      ),
    );
  }
}
