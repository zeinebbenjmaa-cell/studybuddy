import '../../../../core/error/failure.dart';
import '../auth_validators.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      throw const ValidationFailure('Enter your email and password');
    }
    return _repository.signIn(
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
