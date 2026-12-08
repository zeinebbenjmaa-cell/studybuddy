import 'package:flutter/material.dart';

import '../../domain/study_rules.dart';

/// A tab's Generate button. Disabled, with a hint, when the note is too
/// short for the AI tools (F3 AC2). Nothing is generated until it's tapped.
class GeneratePrompt extends StatelessWidget {
  const GeneratePrompt({
    super.key,
    required this.icon,
    required this.label,
    required this.noteContent,
    required this.onGenerate,
  });

  final IconData icon;
  final String label;
  final String noteContent;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final enabled = StudyRules.canUseAi(noteContent);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: enabled ? onGenerate : null,
              child: Text(label),
            ),
            if (!enabled) ...[
              const SizedBox(height: 12),
              const Text(StudyRules.tooShortMessage,
                  textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}
