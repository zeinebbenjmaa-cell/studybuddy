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
import 'tool_card.dart';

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

  /// The saved summary is one "• point" per line.
  List<String> get _points => (state.summary ?? '')
      .split('\n')
      .map((line) => line.replaceFirst(RegExp(r'^\s*•\s*'), '').trim())
      .where((line) => line.isNotEmpty)
      .toList();

  @override
  Widget build(BuildContext context) {
    final generatedAt = state.generatedAt;
    final colors = Theme.of(context).colorScheme;
    final points = _points;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (state.noteChanged) ...[
          Card(
            color: colors.tertiaryContainer,
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Your note changed since this summary'),
            ),
          ),
          const SizedBox(height: 12),
        ],
        ToolCard(
          icon: Icons.description_outlined,
          title: 'Summary',
          trailing: ToolChip(
            points.length == 1 ? '1 key point' : '${points.length} key points',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final point in points) _Point(text: point),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (generatedAt != null)
                    Expanded(
                      child: Text(
                        'Generated ${formatShortDate(generatedAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    )
                  else
                    const Spacer(),
                  FilledButton.tonalIcon(
                    onPressed: canRegenerate ? onRegenerate : null,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Regenerate'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, right: 12),
            child: CircleAvatar(radius: 4, backgroundColor: colors.primary),
          ),
          Expanded(
            child: Text(
              text,
              style:
                  Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
