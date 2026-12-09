import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/show_message.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../../../subjects/presentation/cubit/subjects_cubit.dart';
import '../../../subjects/presentation/cubit/subjects_state.dart';
import '../../../subjects/presentation/widgets/subject_form_sheet.dart';
import '../cubit/notes_cubit.dart';
import 'subject_notes_view.dart';

/// A subject's notes, with the subject's Rename / Delete menu (F2 § 4).
class SubjectNotesPage extends StatelessWidget {
  const SubjectNotesPage({
    super.key,
    required this.subjectId,
    this.subjectName,
  });

  final String subjectId;

  /// Passed from the Subjects list, shown until the live name arrives.
  final String? subjectName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<NotesCubit>()..watch(subjectId)),
        BlocProvider(create: (_) => sl<SubjectsCubit>()..start()),
      ],
      child: _SubjectNotesBody(subjectId: subjectId, fallbackName: subjectName),
    );
  }
}

class _SubjectNotesBody extends StatelessWidget {
  const _SubjectNotesBody({required this.subjectId, this.fallbackName});

  final String subjectId;
  final String? fallbackName;

  Future<void> _rename(BuildContext context, String name) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await showSubjectFormSheet(
      context,
      initialName: name,
      showColors: false,
    );
    if (result == null) return;
    await cubit.renameSubject(subjectId: subjectId, name: result.name);
  }

  Future<void> _delete(BuildContext context, String name) async {
    final cubit = context.read<SubjectsCubit>();
    final count = await cubit.countNotes(subjectId);
    if (!context.mounted) return;
    final notes = switch (count) {
      null => 'all its notes',
      1 => 'its 1 note',
      _ => 'its $count notes',
    };
    final confirmed = await showConfirmDialog(
      context,
      message: 'Delete $name and $notes?',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;
    final deleted = await cubit.deleteSubject(subjectId);
    if (deleted && context.mounted) context.go(AppRoutes.subjects);
  }

  @override
  Widget build(BuildContext context) {
    final subject = context.select<SubjectsCubit, Subject?>(
      (cubit) => cubit.state.subjects
          .where((subject) => subject.id == subjectId)
          .firstOrNull,
    );
    final name = subject?.name ?? fallbackName;
    return BlocListener<SubjectsCubit, SubjectsState>(
      listenWhen: (previous, current) => current.actionError != null,
      listener: (context, state) =>
          showMessageSnackBar(context, state.actionError!),
      child: SubjectNotesView(
        subjectId: subjectId,
        subjectName: name,
        subjectColor: subject?.colorValue,
        onRename: name == null ? null : () => _rename(context, name),
        onDelete: name == null ? null : () => _delete(context, name),
      ),
    );
  }
}
