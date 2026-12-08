import '../entities/note.dart';

/// Notes of one subject of the signed-in user. Implementations throw a
/// `Failure` (`NotFoundFailure` when a note no longer exists).
abstract interface class NotesRepository {
  /// Notes sorted by `updatedAt` descending, updated live.
  Stream<List<Note>> watchNotes(String subjectId);

  Future<Note> getNote({required String subjectId, required String noteId});

  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  });

  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  });

  Future<void> deleteNote({required String subjectId, required String noteId});

  Future<int> countNotes(String subjectId);

  /// Saves an AI summary with `summaryUpdatedAt`. Never changes `updatedAt`.
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  });
}
