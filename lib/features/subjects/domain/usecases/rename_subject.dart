import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../subject_rules.dart';

class RenameSubject {
  const RenameSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String subjectId, required String name}) async {
    final error = SubjectRules.validateName(name);
    if (error != null) throw ValidationFailure(error);
    return _repository.renameSubject(subjectId: subjectId, name: name.trim());
  }
}
