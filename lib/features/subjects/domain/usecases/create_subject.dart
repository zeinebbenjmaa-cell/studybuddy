import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../subject_rules.dart';

class CreateSubject {
  const CreateSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String name, required int colorValue}) async {
    final error = SubjectRules.validateName(name);
    if (error != null) throw ValidationFailure(error);
    if (!SubjectRules.palette.contains(colorValue)) {
      throw const ValidationFailure('Pick a color from the list');
    }
    return _repository.createSubject(name: name.trim(), colorValue: colorValue);
  }
}
