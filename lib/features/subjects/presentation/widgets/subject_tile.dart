import 'package:flutter/material.dart';

import '../../../../core/theme/tints.dart';
import '../../domain/entities/subject.dart';

enum _SubjectAction { rename, picture, removePicture, delete }

/// A grid card tinted with the subject's color: its cover picture or
/// letter, a Rename / picture / Delete menu, and its name (Stitch design).
class SubjectTile extends StatelessWidget {
  const SubjectTile({
    super.key,
    required this.subject,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
    this.onPickCover,
    this.onRemoveCover,
  });

  final Subject subject;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;
  final VoidCallback? onPickCover;
  final VoidCallback? onRemoveCover;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final color = Color(subject.colorValue);
    final ink = Tints.ink(color, brightness);
    return Material(
      color: Tints.background(color, brightness),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Badge(subject: subject, color: color),
                  const Spacer(),
                  _menu(ink),
                ],
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  subject.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menu(Color ink) {
    final cover = subject.cover;
    return PopupMenuButton<_SubjectAction>(
      tooltip: 'Subject options',
      icon: Icon(Icons.more_vert_rounded, color: ink),
      onSelected: (action) => switch (action) {
        _SubjectAction.rename => onRename(),
        _SubjectAction.picture => onPickCover?.call(),
        _SubjectAction.removePicture => onRemoveCover?.call(),
        _SubjectAction.delete => onDelete(),
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: _SubjectAction.rename,
          child: Text('Rename'),
        ),
        if (onPickCover != null)
          PopupMenuItem(
            value: _SubjectAction.picture,
            child: Text(cover == null ? 'Add picture' : 'Change picture'),
          ),
        if (cover != null && onRemoveCover != null)
          const PopupMenuItem(
            value: _SubjectAction.removePicture,
            child: Text('Remove picture'),
          ),
        const PopupMenuItem(
          value: _SubjectAction.delete,
          child: Text('Delete'),
        ),
      ],
    );
  }
}

/// The subject's cover picture, or its first letter on its color.
class _Badge extends StatelessWidget {
  const _Badge({required this.subject, required this.color});

  final Subject subject;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cover = subject.cover;
    final name = subject.name.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox.square(
        dimension: 52,
        child: cover != null
            ? Image.memory(cover, fit: BoxFit.cover)
            : ColoredBox(
                color: color,
                child: Center(
                  child: Text(
                    name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
