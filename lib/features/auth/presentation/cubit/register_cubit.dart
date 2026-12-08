import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/auth_validators.dart';
import '../../domain/usecases/register.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  Future<void> register({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final fieldErrors = RegisterState(
      nameError: AuthValidators.name(displayName),
      emailError: AuthValidators.email(email),
      passwordError: AuthValidators.password(password),
      confirmPasswordError: AuthValidators.confirmPassword(
        password,
        confirmPassword,
      ),
    );
    if (fieldErrors != const RegisterState()) {
      emit(fieldErrors);
      return;
    }

    emit(const RegisterState(status: RegisterStatus.loading));
    try {
      await _register(
        displayName: displayName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      if (isClosed) return;
      emit(const RegisterState(status: RegisterStatus.success));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        RegisterState(status: RegisterStatus.failure, errorMessage: f.message),
      );
    }
  }
}
