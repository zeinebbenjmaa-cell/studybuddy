/// Note rules from the F2 spec.
abstract final class NoteRules {
  static const int maxTitleLength = 80;
  static const int maxContentLength = 20000;

  /// Returns an error message, or null when [title] is valid.
  static String? validateTitle(String title) {
    final length = title.trim().length;
    if (length < 1 || length > maxTitleLength) {
      return 'Title must be 1 to $maxTitleLength characters';
    }
    return null;
  }

  /// Returns an error message, or null when [content] is valid.
  static String? validateContent(String content) {
    if (content.length > maxContentLength) {
      return 'Content must be at most $maxContentLength characters';
    }
    return null;
  }
}
