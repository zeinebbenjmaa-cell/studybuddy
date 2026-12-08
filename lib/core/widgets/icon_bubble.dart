import 'package:flutter/material.dart';

/// A big friendly icon in a soft colored circle.
class IconBubble extends StatelessWidget {
  const IconBubble({super.key, required this.icon, this.size = 96});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * 0.48, color: colors.onPrimaryContainer),
    );
  }
}
