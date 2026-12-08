import '../../../../core/utils/picture_codec.dart';
import '../../domain/appearance_rules.dart';
import '../../domain/entities/appearance.dart';

/// Appearance fields of `users/{uid}` (F4).
abstract final class AppearanceModel {
  static Appearance fromMap(Map<String, Object?>? map) {
    final data = map ?? const {};
    final color = (data['themeColor'] as num?)?.toInt();
    final mode = AppearanceMode.values
        .where((m) => m.name == data['themeMode'])
        .firstOrNull;
    return Appearance(
      colorValue: color != null && AppearanceRules.isValidColor(color)
          ? color
          : AppearanceRules.defaultColor,
      mode: mode ?? AppearanceMode.system,
      photo: PictureCodec.decode(data['photo']),
      banner: PictureCodec.decode(data['banner']),
    );
  }

  static Map<String, Object?> themeToMap({
    required int colorValue,
    required AppearanceMode mode,
  }) =>
      {'themeColor': colorValue, 'themeMode': mode.name};
}
