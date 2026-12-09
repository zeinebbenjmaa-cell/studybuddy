import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/widgets/picture_avatar.dart';

/// "StudyBuddy" top bar, optional banner picture, the greeting and the
/// profile avatar (Stitch design).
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: colors.surfaceContainerLow,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.auto_stories_outlined, color: colors.primary),
              Expanded(
                child: Text(
                  'StudyBuddy',
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(color: colors.primary),
                ),
              ),
              const SizedBox(width: 24),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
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
                          style: textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'What are we studying today?',
                          style: textTheme.bodyLarge
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Tooltip(
                    message: 'Profile',
                    child: InkResponse(
                      onTap: onOpenProfile,
                      radius: 34,
                      child: PictureAvatar(
                        photo: photo,
                        name: userName,
                        radius: 30,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
