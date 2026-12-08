import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../cubit/note_editor_cubit.dart';
import 'note_editor_view.dart';

class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({super.key, required this.subjectId, this.noteId});

  final String subjectId;

  /// Null for a new note.
  final String? noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<NoteEditorCubit>()..load(subjectId: subjectId, noteId: noteId),
      child: NoteEditorView(subjectId: subjectId, noteId: noteId),
    );
  }
}
