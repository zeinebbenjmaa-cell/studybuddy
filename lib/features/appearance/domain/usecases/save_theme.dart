import '../../../../core/error/failure.dart';
import '../appearance_rules.dart';
import '../entities/appearance.dart';
import '../repositories/appearance_repository.dart';

class SaveTheme {
  const SaveTheme(this._repository);

  final AppearanceRepository _repository;

  Future<void> call({
    required int colorValue,
    required AppearanceMode mode,
  }) async {
    if (!AppearanceRules.isValidColor(colorValue)) {
      throw const ValidationFailure('Pick a color from the palette');
    }
    return _repository.saveTheme(colorValue: colorValue, mode: mode);
  }
}
