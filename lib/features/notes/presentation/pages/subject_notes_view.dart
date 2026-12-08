import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';
import '../widgets/note_tile.dart';

class SubjectNotesView extends StatelessWidget {
  const SubjectNotesView({
    super.key,
    required this.subjectId,
    this.subjectName,
  });

  final String subjectId;

  /// Passed from the Subjects list; null when the page is opened directly.
  final String? subjectName;

  @override
  Widget build(BuildContext context) {
    void newNote() => context.push(AppRoutes.newNotePath(subjectId));

    return Scaffold(
      appBar: AppBar(title: Text(subjectName ?? 'Notes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: newNote,
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
      body: BlocBuilder<NotesCubit, NotesState>(
        builder: (context, state) => switch (state.status) {
          NotesStatus.initial ||
          NotesStatus.loading =>
            const Center(child: CircularProgressIndicator()),
          NotesStatus.failure => ErrorRetryView(
              message: state.errorMessage ?? '',
              onRetry: () => context.read<NotesCubit>().watch(subjectId),
            ),
          NotesStatus.success when state.notes.isEmpty => EmptyStateView(
              icon: Icons.note_alt_outlined,
              message: 'No notes yet',
              actionLabel: 'New note',
              onAction: newNote,
            ),
          NotesStatus.success => ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                for (final note in state.notes)
                  NoteTile(
                    note: note,
                    onTap: () => context
                        .push(AppRoutes.editNotePath(subjectId, note.id)),
                  ),
              ],
            ),
        },
      ),
    );
  }
}
