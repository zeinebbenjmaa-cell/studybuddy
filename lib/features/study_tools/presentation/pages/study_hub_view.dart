import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../cubit/study_hub_cubit.dart';
import '../cubit/study_hub_state.dart';
import '../cubit/summary_cubit.dart';
import '../widgets/flashcards_tab.dart';
import '../widgets/quiz_tab.dart';
import '../widgets/summary_tab.dart';

class StudyHubView extends StatelessWidget {
  const StudyHubView({
    super.key,
    required this.subjectId,
    required this.noteId,
  });

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudyHubCubit, StudyHubState>(
      listenWhen: (previous, current) =>
          current.status == StudyHubStatus.success,
      // Show a saved summary at once (AC4), without calling the AI.
      listener: (context, state) =>
          context.read<SummaryCubit>().show(state.note!),
      builder: (context, state) {
        final note = state.note;
        if (state.status == StudyHubStatus.success && note != null) {
          return DefaultTabController(
            length: 3,
            child: Scaffold(
              appBar: AppBar(
                title: Text(note.title),
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(64),
                  child: _PillTabs(),
                ),
              ),
              body: TabBarView(
                children: [
                  SummaryTab(note: note),
                  QuizTab(note: note),
                  FlashcardsTab(note: note),
                ],
              ),
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Study')),
          body: state.status == StudyHubStatus.failure
              ? ErrorRetryView(
                  message: state.errorMessage ?? '',
                  onRetry: () => context.read<StudyHubCubit>().load(
                        subjectId: subjectId,
                        noteId: noteId,
                      ),
                )
              : const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

/// Summary / Quiz / Flashcards as a pill-shaped segmented bar (Stitch
/// design).
class _PillTabs extends StatelessWidget {
  const _PillTabs();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
        ),
        child: TabBar(
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(999),
          ),
          labelColor: colors.onPrimary,
          unselectedLabelColor: colors.onSurfaceVariant,
          splashBorderRadius: BorderRadius.circular(999),
          tabs: const [
            Tab(text: 'Summary', height: 40),
            Tab(text: 'Quiz', height: 40),
            Tab(text: 'Flashcards', height: 40),
          ],
        ),
      ),
    );
  }
}
