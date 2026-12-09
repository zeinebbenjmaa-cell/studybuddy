/// Theme palette and picture limits (F4).
abstract final class AppearanceRules {
  /// Peach (chosen by the developer on 2026-12-09).
  static const int defaultColor = 0xFFF0997B;

  /// The 16 ready-made theme colors, in display order.
  static const List<({String name, int value})> palette = [
    (name: 'Sunny teal', value: 0xFF1D9E75),
    (name: 'Ocean blue', value: 0xFF378ADD),
    (name: 'Berry violet', value: 0xFF7F77DD),
    (name: 'Sunset coral', value: 0xFFD85A30),
    (name: 'Sunshine yellow', value: 0xFFEF9F27),
    (name: 'Leaf green', value: 0xFF639922),
    (name: 'Rose pink', value: 0xFFD4537E),
    (name: 'Cherry red', value: 0xFFE24B4A),
    (name: 'Sky blue', value: 0xFF29A3D6),
    (name: 'Deep indigo', value: 0xFF534AB7),
    (name: 'Lavender', value: 0xFFA77BCA),
    (name: 'Peach', value: 0xFFF0997B),
    (name: 'Forest green', value: 0xFF2E7D32),
    (name: 'Cocoa', value: 0xFF8D5A3B),
    (name: 'Slate', value: 0xFF5F7A8A),
    (name: 'Graphite', value: 0xFF5F5E5A),
  ];

  /// Pictures are shrunk to these sizes when picked.
  static const double photoMaxSide = 400;
  static const double bannerMaxWidth = 1200;
  static const double bannerMaxHeight = 500;
  static const int imageQuality = 80;

  /// Largest picture accepted after shrinking. Keeps each Firestore
  /// document well below its 1 MiB limit (pictures are stored in base64).
  static const int maxPhotoBytes = 150 * 1024;
  static const int maxBannerBytes = 450 * 1024;

  static const String tooBigMessage =
      'This picture is too big. Try another one.';

  /// True for a fully opaque ARGB color.
  static bool isValidColor(int value) =>
      value >= 0xFF000000 && value <= 0xFFFFFFFF;
}
