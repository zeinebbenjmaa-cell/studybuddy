import 'package:equatable/equatable.dart';

enum RegisterStatus { initial, loading, success, failure }

class RegisterState extends Equatable {
  const RegisterState({
    this.status = RegisterStatus.initial,
    this.nameError,
    this.emailError,
    this.passwordError,
    this.confirmPasswordError,
    this.errorMessage,
  });

  final RegisterStatus status;
  final String? nameError;
  final String? emailError;
  final String? passwordError;
  final String? confirmPasswordError;

  /// Error from the server, shown in a snackbar.
  final String? errorMessage;

  @override
  List<Object?> get props => [
        status,
        nameError,
        emailError,
        passwordError,
        confirmPasswordError,
        errorMessage,
      ];
}
