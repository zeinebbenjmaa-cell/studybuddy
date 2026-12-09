import 'package:flutter/material.dart';

/// Gives a button a darker bottom edge so it looks pressable (F4 design).
class Chunky extends StatelessWidget {
  const Chunky({super.key, required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final edge = HSLColor.fromColor(primary);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: enabled
            ? edge.withLightness((edge.lightness - 0.12).clamp(0, 1)).toColor()
            : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(padding: const EdgeInsets.only(bottom: 3), child: child),
    );
  }
}
