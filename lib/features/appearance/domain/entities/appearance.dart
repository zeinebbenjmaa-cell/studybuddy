import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../appearance_rules.dart';

/// Light, dark, or follow the device setting.
enum AppearanceMode { light, dark, system }

/// The signed-in user's look: theme color, mode and personal pictures.
class Appearance extends Equatable {
  const Appearance({
    this.colorValue = AppearanceRules.defaultColor,
    this.mode = AppearanceMode.system,
    this.photo,
    this.banner,
  });

  /// ARGB theme color.
  final int colorValue;
  final AppearanceMode mode;

  /// Profile photo (JPEG bytes), or null to show the initial.
  final Uint8List? photo;

  /// Home banner picture (JPEG bytes), or null for no banner.
  final Uint8List? banner;

  Appearance copyWith({
    int? colorValue,
    AppearanceMode? mode,
    Uint8List? Function()? photo,
    Uint8List? Function()? banner,
  }) =>
      Appearance(
        colorValue: colorValue ?? this.colorValue,
        mode: mode ?? this.mode,
        photo: photo != null ? photo() : this.photo,
        banner: banner != null ? banner() : this.banner,
      );

  @override
  List<Object?> get props => [colorValue, mode, photo, banner];
}
