import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/widgets/picture_avatar.dart';
import '../../domain/entities/app_user.dart';
import 'loading_button.dart';

/// Photo, editable display name, read-only email, Appearance, Save and
/// Sign out.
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
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: PictureAvatar(
            photo: widget.photo,
            name: widget.user.displayName,
            radius: 48,
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Display name'),
        ),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: widget.user.email,
          readOnly: true,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        if (widget.onOpenAppearance != null) ...[
          const SizedBox(height: 16),
          ListTile(
            tileColor: colors.primaryContainer,
            leading: Icon(
              Icons.palette_rounded,
              color: colors.onPrimaryContainer,
            ),
            title: const Text('Appearance'),
            subtitle: const Text('Colors, dark mode and pictures'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: widget.onOpenAppearance,
          ),
        ],
        const SizedBox(height: 24),
        LoadingButton(
          label: 'Save',
          loading: widget.saving,
          onPressed: () => widget.onSave(_name.text),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: widget.onSignOut,
          child: const Text('Sign out'),
        ),
      ],
    );
  }
}
