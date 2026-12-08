import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/study_hub_cubit.dart';
import '../cubit/summary_cubit.dart';
import 'study_hub_view.dart';

/// Creates the hub's Cubits. They live as long as the page, so switching
/// tabs keeps results and leaving the page closes them.
class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    super.key,
    required this.subjectId,
    required this.noteId,
  });

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              sl<StudyHubCubit>()..load(subjectId: subjectId, noteId: noteId),
        ),
        BlocProvider(create: (_) => sl<SummaryCubit>()),
        BlocProvider(create: (_) => sl<QuizCubit>()),
        BlocProvider(create: (_) => sl<FlashcardsCubit>()),
      ],
      child: StudyHubView(subjectId: subjectId, noteId: noteId),
    );
  }
}
