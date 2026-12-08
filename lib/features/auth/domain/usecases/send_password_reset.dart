import '../../../../core/error/failure.dart';
import '../auth_validators.dart';
import '../repositories/auth_repository.dart';

class SendPasswordReset {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call(String email) async {
    final error = AuthValidators.email(email);
    if (error != null) throw ValidationFailure(error);
    return _repository.sendPasswordReset(AuthValidators.normalizeEmail(email));
  }
}
