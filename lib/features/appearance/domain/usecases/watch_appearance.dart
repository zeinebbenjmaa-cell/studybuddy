import '../entities/appearance.dart';
import '../repositories/appearance_repository.dart';

class WatchAppearance {
  const WatchAppearance(this._repository);

  final AppearanceRepository _repository;

  Stream<Appearance> call() => _repository.watchAppearance();
}
