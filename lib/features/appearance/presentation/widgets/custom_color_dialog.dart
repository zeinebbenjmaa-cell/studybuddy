import 'package:flutter/material.dart';

/// Lets the user pick any color with a hue and a brightness slider.
/// Returns the ARGB value, or null if cancelled.
Future<int?> showCustomColorDialog(
  BuildContext context, {
  required int initial,
}) {
  return showDialog<int>(
    context: context,
    builder: (_) => _CustomColorDialog(initial: Color(initial)),
  );
}

class _CustomColorDialog extends StatefulWidget {
  const _CustomColorDialog({required this.initial});

  final Color initial;

  @override
  State<_CustomColorDialog> createState() => _CustomColorDialogState();
}

class _CustomColorDialogState extends State<_CustomColorDialog> {
  late double _hue = HSLColor.fromColor(widget.initial).hue;
  late double _lightness =
      HSLColor.fromColor(widget.initial).lightness.clamp(0.3, 0.6);

  Color get _color => HSLColor.fromAHSL(1, _hue, 0.65, _lightness).toColor();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Your own color'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: _color,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          const SizedBox(height: 16),
          _Label(text: 'Color', icon: Icons.palette_outlined),
          Slider(
            value: _hue,
            max: 359,
            onChanged: (value) => setState(() => _hue = value),
          ),
          _Label(text: 'Brightness', icon: Icons.light_mode_outlined),
          Slider(
            value: _lightness,
            min: 0.3,
            max: 0.6,
            onChanged: (value) => setState(() => _lightness = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_color.toARGB32()),
          child: const Text('Use this color'),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 6),
        Text(text, style: Theme.of(context).textTheme.labelLarge),
      ],
    );
  }
}
