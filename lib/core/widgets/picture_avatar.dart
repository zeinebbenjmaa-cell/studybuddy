import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Round avatar: the user's photo, or the first letter of [name].
class PictureAvatar extends StatelessWidget {
  const PictureAvatar({
    super.key,
    required this.photo,
    required this.name,
    this.radius = 20,
  });

  final Uint8List? photo;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final trimmed = name.trim();
    final picture = photo;
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.primaryContainer,
      foregroundImage: picture == null ? null : MemoryImage(picture),
      child: Text(
        trimmed.isEmpty ? '?' : trimmed[0].toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.9,
          color: colors.onPrimaryContainer,
        ),
      ),
    );
  }
}
