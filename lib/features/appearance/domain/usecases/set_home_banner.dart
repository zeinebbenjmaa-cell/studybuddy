import 'dart:typed_data';

import '../../../../core/error/failure.dart';
import '../appearance_rules.dart';
import '../repositories/appearance_repository.dart';

class SetHomeBanner {
  const SetHomeBanner(this._repository);

  final AppearanceRepository _repository;

  /// Saves [bytes] as the home banner, or removes it when null.
  Future<void> call(Uint8List? bytes) async {
    if (bytes != null && bytes.length > AppearanceRules.maxBannerBytes) {
      throw const ValidationFailure(AppearanceRules.tooBigMessage);
    }
    return _repository.setBanner(bytes);
  }
}
