/// Route paths, from docs/product/features.md § Screen map.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String subjects = '/subjects';
  static const String subjectNotes = '/subjects/:subjectId';
  static const String newNote = '/subjects/:subjectId/notes/new';
  static const String editNote = '/subjects/:subjectId/notes/:noteId';
  static const String studyHub = '/subjects/:subjectId/notes/:noteId/study';
  static const String profile = '/profile';
  static const String appearance = '/profile/appearance';

  static String subjectNotesPath(String subjectId) => '/subjects/$subjectId';

  static String newNotePath(String subjectId) =>
      '/subjects/$subjectId/notes/new';

  static String editNotePath(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId';

  static String studyHubPath(String subjectId, String noteId) =>
      '/subjects/$subjectId/notes/$noteId/study';

  /// Routes a signed-out user may open.
  static const Set<String> public = {login, register, forgotPassword};
}
