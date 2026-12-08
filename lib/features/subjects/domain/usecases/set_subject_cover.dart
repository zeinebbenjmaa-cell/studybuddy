import 'dart:typed_data';

import '../../../../core/error/failure.dart';
import '../../../appearance/domain/appearance_rules.dart';
import '../repositories/subjects_repository.dart';

class SetSubjectCover {
  const SetSubjectCover(this._repository);

  final SubjectsRepository _repository;

  /// Saves [bytes] as the subject's cover picture, or removes it when null.
  Future<void> call({required String subjectId, Uint8List? bytes}) async {
    if (bytes != null && bytes.length > AppearanceRules.maxPhotoBytes) {
      throw const ValidationFailure(AppearanceRules.tooBigMessage);
    }
    return _repository.setCover(subjectId: subjectId, bytes: bytes);
  }
}
