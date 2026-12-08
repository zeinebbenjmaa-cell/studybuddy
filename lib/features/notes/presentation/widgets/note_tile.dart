import 'package:flutter/material.dart';

import '../../../../core/widgets/format_date.dart';
import '../../domain/entities/note.dart';

/// A note's title, first 2 lines of content and last-edited date.
class NoteTile extends StatelessWidget {
  const NoteTile({super.key, required this.note, required this.onTap});

  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final preview = note.content.split('\n').take(2).join('\n');
    final updatedAt = note.updatedAt;
    return ListTile(
      onTap: onTap,
      isThreeLine: true,
      title: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(preview, maxLines: 2, overflow: TextOverflow.ellipsis),
          if (updatedAt != null)
            Text(
              'Edited ${formatShortDate(updatedAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}
