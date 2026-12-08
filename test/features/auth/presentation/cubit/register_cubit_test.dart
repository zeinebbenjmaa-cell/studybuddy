import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockRegister register;
  const user = AppUser(id: '1', email: 'a@b.co', displayName: 'Amira');

  setUp(() => register = MockRegister());

  When<Future<AppUser>> stubRegister() => when(
        () => register(
          displayName: any(named: 'displayName'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          confirmPassword: any(named: 'confirmPassword'),
        ),
      );

  Future<void> submitValid(RegisterCubit cubit) => cubit.register(
        displayName: 'Amira',
        email: 'a@b.co',
        password: 'secret123',
        confirmPassword: 'secret123',
      );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, success] when registration succeeds',
    setUp: () => stubRegister().thenAnswer((_) async => user),
    build: () => RegisterCubit(register),
    act: submitValid,
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(status: RegisterStatus.success),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits [loading, failure] when the email is already used',
    setUp: () => stubRegister()
        .thenThrow(const AuthFailure('This email is already used')),
    build: () => RegisterCubit(register),
    act: submitValid,
    expect: () => const [
      RegisterState(status: RegisterStatus.loading),
      RegisterState(
        status: RegisterStatus.failure,
        errorMessage: 'This email is already used',
      ),
    ],
  );

  blocTest<RegisterCubit, RegisterState>(
    'emits field errors and makes no call when fields are invalid',
    build: () => RegisterCubit(register),
    act: (cubit) => cubit.register(
      displayName: 'A',
      email: 'bad',
      password: 'short',
      confirmPassword: 'other',
    ),
    expect: () => [
      isA<RegisterState>()
          .having((s) => s.status, 'status', RegisterStatus.initial)
          .having((s) => s.nameError, 'nameError', isNotNull)
          .having((s) => s.emailError, 'emailError', isNotNull)
          .having((s) => s.passwordError, 'passwordError', isNotNull)
          .having(
            (s) => s.confirmPasswordError,
            'confirmPasswordError',
            isNotNull,
          ),
    ],
    verify: (_) => verifyNever(
      () => register(
        displayName: any(named: 'displayName'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        confirmPassword: any(named: 'confirmPassword'),
      ),
    ),
  );
}
