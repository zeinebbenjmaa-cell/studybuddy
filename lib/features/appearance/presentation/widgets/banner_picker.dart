import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/widgets/pick_image.dart';
import '../../domain/appearance_rules.dart';

/// Preview of the home banner with Change / Remove.
class BannerPicker extends StatelessWidget {
  const BannerPicker({
    super.key,
    required this.banner,
    required this.onChanged,
  });

  final Uint8List? banner;
  final ValueChanged<Uint8List?> onChanged;

  Future<void> _pick() async {
    final bytes = await pickImage(
      maxWidth: AppearanceRules.bannerMaxWidth,
      maxHeight: AppearanceRules.bannerMaxHeight,
      quality: AppearanceRules.imageQuality,
    );
    if (bytes != null) onChanged(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final picture = banner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _pick,
            child: SizedBox(
              height: 120,
              child: picture == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_rounded,
                            size: 36, color: colors.primary),
                        const SizedBox(height: 4),
                        const Text('Add a picture'),
                      ],
                    )
                  : Image.memory(picture, fit: BoxFit.cover),
            ),
          ),
        ),
        if (picture != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: _pick, child: const Text('Change')),
              TextButton(
                onPressed: () => onChanged(null),
                child: const Text('Remove'),
              ),
            ],
          ),
      ],
    );
  }
}
