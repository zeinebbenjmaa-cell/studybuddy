import 'package:flutter/material.dart';

/// "Study it your way" card above an existing note (Stitch design).
class StudyCard extends StatelessWidget {
  const StudyCard({super.key, required this.onStudy});

  final VoidCallback onStudy;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.school_outlined, color: colors.onPrimary),
                    const SizedBox(width: 8),
                    Text(
                      'Study it your way',
                      style: textTheme.titleMedium
                          ?.copyWith(color: colors.onPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Turn this note into a summary, quiz or flashcards.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: onStudy,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Study now'),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.primary,
                    minimumSize: const Size(0, 42),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colors.onPrimary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.auto_awesome_rounded, color: colors.onPrimary),
          ),
        ],
      ),
    );
  }
}
