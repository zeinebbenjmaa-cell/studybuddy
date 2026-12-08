import '../../../../core/error/failure.dart';
import '../note_rules.dart';
import '../repositories/notes_repository.dart';

class UpdateNote {
  const UpdateNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    final error =
        NoteRules.validateTitle(title) ?? NoteRules.validateContent(content);
    if (error != null) throw ValidationFailure(error);
    return _repository.updateNote(
      subjectId: subjectId,
      noteId: noteId,
      title: title.trim(),
      content: content,
    );
  }
}
