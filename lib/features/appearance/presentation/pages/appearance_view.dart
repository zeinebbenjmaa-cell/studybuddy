import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/pick_image.dart';
import '../../../../core/widgets/picture_avatar.dart';
import '../../../../core/widgets/show_message.dart';
import '../../domain/appearance_rules.dart';
import '../../domain/entities/appearance.dart';
import '../cubit/appearance_cubit.dart';
import '../cubit/appearance_state.dart';
import '../widgets/banner_picker.dart';
import '../widgets/color_palette.dart';

class AppearanceView extends StatelessWidget {
  const AppearanceView({super.key, this.userName = ''});

  /// Shown as the initial when there is no photo.
  final String userName;

  Future<void> _pickPhoto(AppearanceCubit cubit) async {
    final bytes = await pickImage(
      maxWidth: AppearanceRules.photoMaxSide,
      maxHeight: AppearanceRules.photoMaxSide,
      quality: AppearanceRules.imageQuality,
    );
    if (bytes != null) await cubit.setPhoto(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AppearanceCubit>();
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: BlocConsumer<AppearanceCubit, AppearanceState>(
        listenWhen: (previous, current) => current.actionError != null,
        listener: (context, state) =>
            showMessageSnackBar(context, state.actionError!),
        builder: (context, state) {
          final appearance = state.appearance;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Center(
                child: PictureAvatar(
                  photo: appearance.photo,
                  name: userName,
                  radius: 48,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => _pickPhoto(cubit),
                    child: Text(
                      appearance.photo == null ? 'Add a photo' : 'Change photo',
                    ),
                  ),
                  if (appearance.photo != null)
                    TextButton(
                      onPressed: () => cubit.setPhoto(null),
                      child: const Text('Remove'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Color theme', style: textTheme.titleMedium),
              const SizedBox(height: 12),
              ColorPalette(
                selected: appearance.colorValue,
                onSelected: cubit.setColor,
              ),
              const SizedBox(height: 28),
              Text('Mode', style: textTheme.titleMedium),
              const SizedBox(height: 12),
              SegmentedButton<AppearanceMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: AppearanceMode.light,
                    icon: Icon(Icons.light_mode_rounded),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: AppearanceMode.dark,
                    icon: Icon(Icons.dark_mode_rounded),
                    label: Text('Dark'),
                  ),
                  ButtonSegment(
                    value: AppearanceMode.system,
                    icon: Icon(Icons.brightness_auto_rounded),
                    label: Text('Auto'),
                  ),
                ],
                selected: {appearance.mode},
                onSelectionChanged: (modes) => cubit.setMode(modes.first),
              ),
              const SizedBox(height: 28),
              Text('Home banner picture', style: textTheme.titleMedium),
              const SizedBox(height: 12),
              BannerPicker(
                banner: appearance.banner,
                onChanged: cubit.setBanner,
              ),
            ],
          );
        },
      ),
    );
  }
}
