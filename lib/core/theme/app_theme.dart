import 'package:flutter/material.dart';

/// Material 3 light and dark themes.
abstract final class AppTheme {
  static const Color _seed = Colors.indigo;

  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      );

  static ThemeData get dark => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      );
}
