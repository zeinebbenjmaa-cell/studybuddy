import '../repositories/notes_repository.dart';

class CountNotes {
  const CountNotes(this._repository);

  final NotesRepository _repository;

  Future<int> call(String subjectId) => _repository.countNotes(subjectId);
}
