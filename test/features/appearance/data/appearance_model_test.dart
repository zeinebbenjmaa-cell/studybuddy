import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/appearance/data/models/appearance_model.dart';
import 'package:studybuddy/features/appearance/domain/appearance_rules.dart';
import 'package:studybuddy/features/appearance/domain/entities/appearance.dart';

void main() {
  test('reads color, mode and pictures', () {
    final appearance = AppearanceModel.fromMap({
      'themeColor': 0xFF378ADD,
      'themeMode': 'dark',
      'photo': base64Encode([1, 2]),
      'banner': base64Encode([3]),
    });

    expect(appearance.colorValue, 0xFF378ADD);
    expect(appearance.mode, AppearanceMode.dark);
    expect(appearance.photo, [1, 2]);
    expect(appearance.banner, [3]);
  });

  test('uses the defaults for a missing or invalid document', () {
    expect(AppearanceModel.fromMap(null), const Appearance());
    expect(
      AppearanceModel.fromMap({
        'themeColor': 12,
        'themeMode': 'neon',
        'photo': '%%%',
      }),
      const Appearance(
        colorValue: AppearanceRules.defaultColor,
        mode: AppearanceMode.system,
      ),
    );
  });

  test('writes the theme fields', () {
    expect(
      AppearanceModel.themeToMap(
        colorValue: 0xFF1D9E75,
        mode: AppearanceMode.light,
      ),
      {'themeColor': 0xFF1D9E75, 'themeMode': 'light'},
    );
  });
}
