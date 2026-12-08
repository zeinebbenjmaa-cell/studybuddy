import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSignIn signIn;
  const user = AppUser(id: '1', email: 'a@b.co', displayName: 'Amira');

  setUp(() => signIn = MockSignIn());

  When<Future<AppUser>> stubSignIn() => when(
        () => signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, success] when sign-in succeeds',
    setUp: () => stubSignIn().thenAnswer((_) async => user),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.signIn(email: 'a@b.co', password: 'secret123'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(status: LoginStatus.success),
    ],
    verify: (_) =>
        verify(() => signIn(email: 'a@b.co', password: 'secret123')).called(1),
  );

  blocTest<LoginCubit, LoginState>(
    'emits [loading, failure] with the message when sign-in fails',
    setUp: () =>
        stubSignIn().thenThrow(const AuthFailure('Wrong email or password')),
    build: () => LoginCubit(signIn),
    act: (cubit) => cubit.signIn(email: 'a@b.co', password: 'nope1234'),
    expect: () => const [
      LoginState(status: LoginStatus.loading),
      LoginState(
        status: LoginStatus.failure,
        errorMessage: 'Wrong email or password',
      ),
    ],
  );
}
