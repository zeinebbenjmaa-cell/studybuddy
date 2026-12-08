import 'package:flutter/material.dart';

/// Soft background and readable text colors made from one color (for
/// subject cards and colored bubbles), in light and dark mode.
abstract final class Tints {
  static Color background(Color color, Brightness brightness) =>
      Color.alphaBlend(
        color.withValues(alpha: brightness == Brightness.dark ? 0.22 : 0.14),
        brightness == Brightness.dark ? const Color(0xFF1C1B1F) : Colors.white,
      );

  static Color ink(Color color, Brightness brightness) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness(brightness == Brightness.dark ? 0.82 : 0.25)
        .toColor();
  }
}
