import 'dart:typed_data';

import '../../../../core/error/failure.dart';
import '../appearance_rules.dart';
import '../repositories/appearance_repository.dart';

class SetProfilePhoto {
  const SetProfilePhoto(this._repository);

  final AppearanceRepository _repository;

  /// Saves [bytes] as the profile photo, or removes it when null.
  Future<void> call(Uint8List? bytes) async {
    if (bytes != null && bytes.length > AppearanceRules.maxPhotoBytes) {
      throw const ValidationFailure(AppearanceRules.tooBigMessage);
    }
    return _repository.setPhoto(bytes);
  }
}
