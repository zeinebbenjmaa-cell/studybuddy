import 'package:flutter/material.dart';

import '../../../../core/theme/tints.dart';
import '../../domain/entities/subject.dart';

enum _SubjectAction { rename, picture, removePicture, delete }

/// A subject card tinted with its color, showing its cover picture or
/// initial, with a Rename / Change picture / Delete menu.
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
    final cover = subject.cover;
    return Material(
      color: Tints.background(color, brightness),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox.square(
                  dimension: 56,
                  child: cover != null
                      ? Image.memory(cover, fit: BoxFit.cover)
                      : ColoredBox(
                          color: color,
                          child: Center(
                            child: Text(
                              subject.name.trim().isEmpty
                                  ? '?'
                                  : subject.name.trim()[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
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
              PopupMenuButton<_SubjectAction>(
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
                      child: Text(
                          cover == null ? 'Add picture' : 'Change picture'),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
