import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../cubit/notes_cubit.dart';
import 'subject_notes_view.dart';

class SubjectNotesPage extends StatelessWidget {
  const SubjectNotesPage({
    super.key,
    required this.subjectId,
    this.subjectName,
  });

  final String subjectId;
  final String? subjectName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotesCubit>()..watch(subjectId),
      child: SubjectNotesView(subjectId: subjectId, subjectName: subjectName),
    );
  }
}
