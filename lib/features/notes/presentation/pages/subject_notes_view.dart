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
    this.subjectColor,
    this.onRename,
    this.onDelete,
  });

  final String subjectId;

  /// The subject's name; null until it is known.
  final String? subjectName;

  /// The subject's ARGB color, shown as a dot before its name.
  final int? subjectColor;

  /// Subject menu actions (F2 § 4). The menu is hidden when both are null.
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    void newNote() => context.push(AppRoutes.newNotePath(subjectId));

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (subjectColor != null) ...[
              CircleAvatar(radius: 6, backgroundColor: Color(subjectColor!)),
              const SizedBox(width: 10),
            ],
            Flexible(
              child:
                  Text(subjectName ?? 'Notes', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          if (onRename != null || onDelete != null)
            PopupMenuButton<VoidCallback>(
              tooltip: 'Subject options',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (action) => action(),
              itemBuilder: (context) => [
                if (onRename != null)
                  PopupMenuItem(value: onRename, child: const Text('Rename')),
                if (onDelete != null)
                  PopupMenuItem(value: onDelete, child: const Text('Delete')),
              ],
            ),
        ],
      ),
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
              icon: Icons.edit_note_rounded,
              message: 'No notes yet',
              actionLabel: 'New note',
              onAction: newNote,
            ),
          NotesStatus.success => ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
                  child: Text(
                    state.notes.length == 1
                        ? '1 note'
                        : '${state.notes.length} notes',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
                for (final note in state.notes) ...[
                  NoteTile(
                    note: note,
                    onTap: () => context
                        .push(AppRoutes.editNotePath(subjectId, note.id)),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
        },
      ),
    );
  }
}
