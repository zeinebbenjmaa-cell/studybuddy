import 'package:flutter/material.dart';

import '../../../../core/widgets/confirm_dialog.dart';
import '../../domain/entities/note.dart';
import '../../domain/note_rules.dart';

/// Title and content fields with Save, and Study / Delete for an existing
/// note. Asks "Discard changes?" when leaving with unsaved edits.
class NoteForm extends StatefulWidget {
  const NoteForm({
    super.key,
    required this.note,
    required this.saving,
    required this.onSave,
    required this.onDelete,
    required this.onStudy,
  });

  /// The note being edited, or null for a new note.
  final Note? note;
  final bool saving;
  final void Function(String title, String content) onSave;
  final VoidCallback onDelete;
  final VoidCallback onStudy;

  @override
  State<NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<NoteForm> {
  late final String _initialTitle = widget.note?.title ?? '';
  late final String _initialContent = widget.note?.content ?? '';
  late final _title = TextEditingController(text: _initialTitle)
    ..addListener(_refresh);
  late final _content = TextEditingController(text: _initialContent)
    ..addListener(_refresh);

  bool get _dirty =>
      _title.text != _initialTitle || _content.text != _initialContent;

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _confirmLeave() async {
    final navigator = Navigator.of(context);
    final discard = await showConfirmDialog(
      context,
      message: 'Discard changes?',
      confirmLabel: 'Discard',
    );
    if (discard && mounted) navigator.pop();
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showConfirmDialog(
      context,
      message: 'Delete this note?',
      confirmLabel: 'Delete',
    );
    if (confirmed) widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.note != null;
    return PopScope(
      canPop: !_dirty || widget.saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(existing ? 'Edit note' : 'New note'),
          actions: [
            if (existing) ...[
              IconButton(
                tooltip: 'Study',
                icon: const Icon(Icons.school_outlined),
                onPressed: widget.onStudy,
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: widget.saving ? null : _confirmDelete,
              ),
            ],
            TextButton(
              onPressed: widget.saving
                  ? null
                  : () => widget.onSave(_title.text, _content.text),
              child: const Text('Save'),
            ),
          ],
          bottom: widget.saving
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(4),
                  child: LinearProgressIndicator(),
                )
              : null,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (existing) ...[
              _StudyCard(onStudy: widget.onStudy),
              const SizedBox(height: 16),
            ],
            TextField(
              controller: _title,
              maxLength: NoteRules.maxTitleLength,
              style: Theme.of(context).textTheme.titleLarge,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _content,
              minLines: 10,
              maxLines: null,
              maxLength: NoteRules.maxContentLength,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                labelText: 'Content',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Study it your way" card shown above an existing note.
class _StudyCard extends StatelessWidget {
  const _StudyCard({required this.onStudy});

  final VoidCallback onStudy;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: colors.primaryContainer,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onStudy,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child:
                    Icon(Icons.auto_awesome_rounded, color: colors.onPrimary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Study it your way',
                      style: textTheme.titleMedium
                          ?.copyWith(color: colors.onPrimaryContainer),
                    ),
                    Text(
                      'Summary, quiz and flashcards with AI',
                      style: textTheme.bodySmall
                          ?.copyWith(color: colors.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onPrimaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
