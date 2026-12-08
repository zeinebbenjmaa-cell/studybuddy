import 'package:flutter/material.dart';

import '../../domain/subject_rules.dart';

/// Opens the subject bottom sheet. Returns the name and color, or null if
/// dismissed. Rename passes [initialName] and hides the colors.
Future<({String name, int colorValue})?> showSubjectFormSheet(
  BuildContext context, {
  String initialName = '',
  bool showColors = true,
}) {
  return showModalBottomSheet<({String name, int colorValue})>(
    context: context,
    isScrollControlled: true,
    builder: (_) =>
        SubjectFormSheet(initialName: initialName, showColors: showColors),
  );
}

class SubjectFormSheet extends StatefulWidget {
  const SubjectFormSheet({
    super.key,
    required this.initialName,
    required this.showColors,
  });

  final String initialName;
  final bool showColors;

  @override
  State<SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends State<SubjectFormSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initialName,
  );
  int _color = SubjectRules.palette.first;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final error = SubjectRules.validateName(_name.text);
    if (error != null) return setState(() => _error = error);
    Navigator.of(context).pop((name: _name.text, colorValue: _color));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: SubjectRules.maxNameLength,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(labelText: 'Name', errorText: _error),
          ),
          if (widget.showColors) ...[
            const SizedBox(height: 8),
            _ColorPicker(
              selected: _color,
              onSelected: (color) => setState(() => _color = color),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: const Text('Save')),
        ],
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final color in SubjectRules.palette)
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onSelected(color),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Color(color),
              child: color == selected
                  ? const Icon(Icons.check, color: Colors.white)
                  : null,
            ),
          ),
      ],
    );
  }
}
