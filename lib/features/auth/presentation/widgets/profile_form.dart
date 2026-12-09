import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/widgets/field_label.dart';
import '../../../../core/widgets/picture_avatar.dart';
import '../../domain/entities/app_user.dart';
import 'loading_button.dart';

/// Photo, editable display name, read-only email, Appearance, then Save and
/// Sign out at the bottom (Stitch design).
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.user,
    required this.saving,
    required this.onSave,
    required this.onSignOut,
    this.photo,
    this.onOpenAppearance,
  });

  final AppUser user;
  final bool saving;
  final ValueChanged<String> onSave;
  final VoidCallback onSignOut;
  final Uint8List? photo;
  final VoidCallback? onOpenAppearance;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.user.displayName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appearance = widget.onOpenAppearance;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Center(
                child: _AvatarWithBadge(
                  photo: widget.photo,
                  name: widget.user.displayName,
                  onTap: appearance,
                ),
              ),
              const SizedBox(height: 28),
              const FieldLabel('Display name'),
              TextField(controller: _name),
              const SizedBox(height: 20),
              const FieldLabel('Email'),
              TextFormField(
                initialValue: widget.user.email,
                readOnly: true,
                decoration: const InputDecoration(
                  suffixIcon: Icon(Icons.lock_outline_rounded),
                ),
              ),
              if (appearance != null) ...[
                const SizedBox(height: 24),
                _AppearanceCard(onTap: appearance),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LoadingButton(
                  label: 'Save',
                  loading: widget.saving,
                  onPressed: () => widget.onSave(_name.text),
                ),
                const SizedBox(height: 10),
                FilledButton.tonal(
                  onPressed: widget.onSignOut,
                  child: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AvatarWithBadge extends StatelessWidget {
  const _AvatarWithBadge({
    required this.photo,
    required this.name,
    this.onTap,
  });

  final Uint8List? photo;
  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        PictureAvatar(photo: photo, name: name, radius: 64),
        Positioned(
          right: 0,
          bottom: 0,
          child: Material(
            color: colors.surface,
            shape: const CircleBorder(),
            elevation: 1,
            child: IconButton(
              tooltip: 'Change photo',
              onPressed: onTap,
              icon: Icon(Icons.photo_camera_outlined, color: colors.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.palette_outlined, color: colors.onPrimaryContainer),
        ),
        title: const Text('Appearance'),
        subtitle: const Text('Theme color, light/dark mode and pictures'),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
