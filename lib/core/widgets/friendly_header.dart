import 'package:flutter/material.dart';

/// Playful header for the sign-in screens: bubbles, the app icon, a greeting.
class FriendlyHeader extends StatelessWidget {
  const FriendlyHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.auto_stories_rounded,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 150,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Stack(
            children: [
              _Bubble(
                size: 110,
                top: -30,
                right: -20,
                color: colors.tertiaryContainer,
              ),
              _Bubble(
                size: 64,
                bottom: -20,
                left: 24,
                color: colors.secondaryContainer,
              ),
              _Bubble(size: 22, top: 26, left: 60, color: colors.surface),
              Center(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(icon, size: 40, color: colors.onPrimary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(title, style: textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.size,
    required this.color,
    this.top,
    this.right,
    this.bottom,
    this.left,
  });

  final double size;
  final Color color;
  final double? top;
  final double? right;
  final double? bottom;
  final double? left;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      right: right,
      bottom: bottom,
      left: left,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
