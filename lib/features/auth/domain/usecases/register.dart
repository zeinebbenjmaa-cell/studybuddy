import '../../../../core/error/failure.dart';
import '../auth_validators.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final error = AuthValidators.name(displayName) ??
        AuthValidators.email(email) ??
        AuthValidators.password(password) ??
        AuthValidators.confirmPassword(password, confirmPassword);
    if (error != null) throw ValidationFailure(error);

    return _repository.register(
      displayName: displayName.trim(),
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
