import 'package:flutter/material.dart';

import '../../domain/entities/subject.dart';

enum _SubjectAction { rename, delete }

/// A subject's color and name, with a Rename / Delete menu.
class SubjectTile extends StatelessWidget {
  const SubjectTile({
    super.key,
    required this.subject,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final Subject subject;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(backgroundColor: Color(subject.colorValue)),
      title: Text(subject.name),
      onTap: onTap,
      trailing: PopupMenuButton<_SubjectAction>(
        tooltip: 'Subject options',
        onSelected: (action) => switch (action) {
          _SubjectAction.rename => onRename(),
          _SubjectAction.delete => onDelete(),
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: _SubjectAction.rename, child: Text('Rename')),
          PopupMenuItem(value: _SubjectAction.delete, child: Text('Delete')),
        ],
      ),
    );
  }
}
