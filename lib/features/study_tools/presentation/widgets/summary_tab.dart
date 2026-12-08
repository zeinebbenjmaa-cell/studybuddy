import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/format_date.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/study_rules.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/summary_state.dart';
import 'generate_prompt.dart';
import 'generating_view.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SummaryCubit>();
    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) => switch (state.status) {
        SummaryStatus.initial || SummaryStatus.idle => GeneratePrompt(
            icon: Icons.lightbulb_rounded,
            label: 'Generate summary',
            noteContent: note.content,
            onGenerate: () => cubit.generate(note),
          ),
        SummaryStatus.loading => const GeneratingView(),
        SummaryStatus.failure => ErrorRetryView(
            message: state.errorMessage ?? '',
            onRetry: () => cubit.generate(note),
          ),
        SummaryStatus.success => _SummaryResult(
            state: state,
            canRegenerate: StudyRules.canUseAi(note.content),
            onRegenerate: () => cubit.generate(note),
          ),
      },
    );
  }
}

class _SummaryResult extends StatelessWidget {
  const _SummaryResult({
    required this.state,
    required this.canRegenerate,
    required this.onRegenerate,
  });

  final SummaryState state;
  final bool canRegenerate;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    final generatedAt = state.generatedAt;
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (state.noteChanged)
          Card(
            color: colors.tertiaryContainer,
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Your note changed since this summary'),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            state.summary ?? '',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
        ),
        if (generatedAt != null) ...[
          const SizedBox(height: 12),
          Text(
            'Generated ${formatShortDate(generatedAt)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: canRegenerate ? onRegenerate : null,
          child: const Text('Regenerate'),
        ),
      ],
    );
  }
}
