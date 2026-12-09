import 'package:flutter/material.dart';

/// Full-width banner for the sign-in screens (Stitch design): optional back
/// arrow, the app logo with "StudyBuddy", a title and a subtitle.
class FriendlyHeader extends StatelessWidget {
  const FriendlyHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.auto_stories_rounded,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  /// Shows a back arrow when set.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final ink = colors.onPrimaryContainer;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.paddingOf(context).top + (onBack == null ? 32 : 8),
        24,
        28,
      ),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null) ...[
            IconButton(
              tooltip: 'Back',
              onPressed: onBack,
              icon: Icon(Icons.arrow_back_rounded, color: ink),
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 26, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Text(
                'StudyBuddy',
                style: textTheme.titleLarge?.copyWith(color: ink),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(title, style: textTheme.headlineMedium?.copyWith(color: ink)),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: textTheme.bodyLarge?.copyWith(
              color: ink.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
