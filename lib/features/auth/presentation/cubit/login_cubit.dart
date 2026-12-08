import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_in.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  Future<void> signIn({required String email, required String password}) async {
    emit(const LoginState(status: LoginStatus.loading));
    try {
      await _signIn(email: email, password: password);
      if (isClosed) return;
      emit(const LoginState(status: LoginStatus.success));
    } on Failure catch (f) {
      if (isClosed) return;
      emit(LoginState(status: LoginStatus.failure, errorMessage: f.message));
    }
  }
}
