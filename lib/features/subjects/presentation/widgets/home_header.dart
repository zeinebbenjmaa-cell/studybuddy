import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/widgets/picture_avatar.dart';

/// Optional banner picture, the greeting and the profile avatar.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.userName,
    required this.photo,
    required this.banner,
    required this.onOpenProfile,
  });

  final String userName;
  final Uint8List? photo;
  final Uint8List? banner;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final picture = banner;
    final firstName = userName.trim().split(' ').first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (picture != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 130,
                child: Image.memory(picture, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      firstName.isEmpty ? 'Hi there' : 'Hi $firstName',
                      style: textTheme.titleSmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    Text(
                      'What are we studying today?',
                      style: textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Tooltip(
                message: 'Profile',
                child: InkResponse(
                  onTap: onOpenProfile,
                  radius: 32,
                  child: PictureAvatar(
                    photo: photo,
                    name: userName,
                    radius: 26,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
