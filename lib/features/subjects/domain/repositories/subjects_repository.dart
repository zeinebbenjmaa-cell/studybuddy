import '../entities/subject.dart';

/// Subjects of the signed-in user. Implementations throw a `Failure`.
abstract interface class SubjectsRepository {
  /// Subjects sorted by `createdAt` ascending, updated live.
  Stream<List<Subject>> watchSubjects();

  Future<void> createSubject({required String name, required int colorValue});

  Future<void> renameSubject({required String subjectId, required String name});

  /// Deletes the subject and all its notes.
  Future<void> deleteSubject(String subjectId);
}
