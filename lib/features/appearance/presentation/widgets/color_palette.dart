import 'package:flutter/material.dart';

import '../../domain/appearance_rules.dart';
import 'custom_color_dialog.dart';

/// The 16 theme colors plus a "Custom" swatch that opens a color slider.
class ColorPalette extends StatelessWidget {
  const ColorPalette({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final int selected;
  final ValueChanged<int> onSelected;

  Future<void> _custom(BuildContext context) async {
    final color = await showCustomColorDialog(context, initial: selected);
    if (color != null) onSelected(color);
  }

  @override
  Widget build(BuildContext context) {
    final isCustom = !AppearanceRules.palette.any((c) => c.value == selected);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final color in AppearanceRules.palette)
          _Swatch(
            tooltip: color.name,
            color: Color(color.value),
            selected: color.value == selected,
            onTap: () => onSelected(color.value),
          ),
        _Swatch(
          tooltip: 'Custom color',
          color: isCustom ? Color(selected) : null,
          selected: isCustom,
          onTap: () => _custom(context),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.tooltip,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String tooltip;

  /// Null draws the rainbow "custom" swatch.
  final Color? color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final fill = color;
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 44,
          height: 44,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? onSurface : Colors.transparent,
              width: 2.5,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              gradient: fill == null
                  ? const SweepGradient(
                      colors: [
                        Colors.red,
                        Colors.yellow,
                        Colors.green,
                        Colors.cyan,
                        Colors.blue,
                        Colors.purple,
                        Colors.red,
                      ],
                    )
                  : null,
            ),
            child: selected
                ? const Icon(Icons.check_rounded, color: Colors.white)
                : fill == null
                    ? const Icon(Icons.add_rounded, color: Colors.white)
                    : null,
          ),
        ),
      ),
    );
  }
}
