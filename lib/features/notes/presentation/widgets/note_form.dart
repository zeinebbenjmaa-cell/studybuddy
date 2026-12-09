import 'package:flutter/material.dart';

import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/field_label.dart';
import '../../domain/entities/note.dart';
import '../../domain/note_rules.dart';
import 'study_card.dart';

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

  List<Widget> _actions(ColorScheme colors) {
    final existing = widget.note != null;
    return [
      IconButton(
        tooltip: 'Save',
        icon: const Icon(Icons.check_rounded),
        color: colors.primary,
        onPressed: widget.saving
            ? null
            : () => widget.onSave(_title.text, _content.text),
      ),
      if (existing) ...[
        IconButton(
          tooltip: 'Study',
          icon: const Icon(Icons.auto_awesome_outlined),
          color: colors.primary,
          onPressed: widget.onStudy,
        ),
        IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline_rounded),
          color: colors.error,
          onPressed: widget.saving ? null : _confirmDelete,
        ),
      ],
      const SizedBox(width: 4),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final existing = widget.note != null;
    return PopScope(
      canPop: !_dirty || widget.saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(existing ? 'Edit note' : 'New note'),
          actions: _actions(colors),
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
              StudyCard(onStudy: widget.onStudy),
              const SizedBox(height: 24),
            ],
            const FieldLabel('Title'),
            TextField(
              controller: _title,
              maxLength: NoteRules.maxTitleLength,
              style: Theme.of(context).textTheme.titleMedium,
              decoration: const InputDecoration(hintText: 'Give it a title'),
            ),
            const SizedBox(height: 12),
            const FieldLabel('Content'),
            TextField(
              controller: _content,
              minLines: 10,
              maxLines: null,
              maxLength: NoteRules.maxContentLength,
              keyboardType: TextInputType.multiline,
              style: const TextStyle(height: 1.6),
              decoration: const InputDecoration(
                hintText: 'Write or paste your course notes here',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
