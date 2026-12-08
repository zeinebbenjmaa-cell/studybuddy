import '../../../../core/error/failure.dart';
import '../note_rules.dart';
import '../repositories/notes_repository.dart';

class CreateNote {
  const CreateNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    final error =
        NoteRules.validateTitle(title) ?? NoteRules.validateContent(content);
    if (error != null) throw ValidationFailure(error);
    return _repository.createNote(
      subjectId: subjectId,
      title: title.trim(),
      content: content,
    );
  }
}
