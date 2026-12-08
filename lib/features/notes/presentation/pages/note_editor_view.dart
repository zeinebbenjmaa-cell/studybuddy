import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/show_message.dart';
import '../cubit/note_editor_cubit.dart';
import '../cubit/note_editor_state.dart';
import '../widgets/note_form.dart';

class NoteEditorView extends StatelessWidget {
  const NoteEditorView({super.key, required this.subjectId, this.noteId});

  final String subjectId;

  /// Null for a new note.
  final String? noteId;

  void _onStateChanged(BuildContext context, NoteEditorState state) {
    final backToList = AppRoutes.subjectNotesPath(subjectId);
    switch (state.status) {
      case NoteEditorStatus.saved:
      case NoteEditorStatus.deleted:
        context.go(backToList);
      case NoteEditorStatus.notFound:
        showMessageSnackBar(context, state.errorMessage ?? '');
        context.go(backToList);
      case NoteEditorStatus.failure:
        showMessageSnackBar(context, state.errorMessage ?? '');
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NoteEditorCubit>();
    return BlocConsumer<NoteEditorCubit, NoteEditorState>(
      listener: _onStateChanged,
      builder: (context, state) => switch (state.status) {
        NoteEditorStatus.initial ||
        NoteEditorStatus.loading ||
        NoteEditorStatus.notFound =>
          Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          ),
        NoteEditorStatus.loadFailure => Scaffold(
            appBar: AppBar(),
            body: ErrorRetryView(
              message: state.errorMessage ?? '',
              onRetry: () => cubit.load(subjectId: subjectId, noteId: noteId),
            ),
          ),
        _ => NoteForm(
            note: state.note,
            saving: state.status == NoteEditorStatus.saving,
            onSave: (title, content) =>
                cubit.save(title: title, content: content),
            onDelete: cubit.delete,
            onStudy: () {
              final note = state.note;
              if (note != null) {
                context.push(AppRoutes.studyHubPath(subjectId, note.id));
              }
            },
          ),
      },
    );
  }
}
