import 'package:flutter/material.dart';

import '../../domain/entities/app_user.dart';
import 'loading_button.dart';

/// Editable display name, read-only email, Save and Sign out.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.user,
    required this.saving,
    required this.onSave,
    required this.onSignOut,
  });

  final AppUser user;
  final bool saving;
  final ValueChanged<String> onSave;
  final VoidCallback onSignOut;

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
    final name = widget.user.displayName.trim();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        CircleAvatar(
          radius: 40,
          child: Text(
            name.isEmpty ? '?' : name[0].toUpperCase(),
            style: Theme.of(context).textTheme.headlineMedium,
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
        const SizedBox(height: 24),
        LoadingButton(
          label: 'Save',
          loading: widget.saving,
          onPressed: () => widget.onSave(_name.text),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
            onPressed: widget.onSignOut, child: const Text('Sign out')),
      ],
    );
  }
}
