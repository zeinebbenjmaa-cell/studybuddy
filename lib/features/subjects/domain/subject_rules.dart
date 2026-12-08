/// Subject rules from the F2 spec.
abstract final class SubjectRules {
  static const int maxNameLength = 40;

  /// Fixed palette of 8 colors (ARGB): indigo, teal, green, amber, orange,
  /// red, pink, purple.
  static const List<int> palette = [
    0xFF3F51B5,
    0xFF009688,
    0xFF4CAF50,
    0xFFFFC107,
    0xFFFF9800,
    0xFFF44336,
    0xFFE91E63,
    0xFF9C27B0,
  ];

  /// Returns an error message, or null when [name] is valid.
  static String? validateName(String name) {
    final length = name.trim().length;
    if (length < 1 || length > maxNameLength) {
      return 'Name must be 1 to $maxNameLength characters';
    }
    return null;
  }
}
