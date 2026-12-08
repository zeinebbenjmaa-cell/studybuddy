import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSendPasswordReset sendPasswordReset;

  setUp(() => sendPasswordReset = MockSendPasswordReset());

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, sent] when the link is sent',
    setUp: () => when(() => sendPasswordReset(any())).thenAnswer((_) async {}),
    build: () => ForgotPasswordCubit(sendPasswordReset),
    act: (cubit) => cubit.sendLink('a@b.co'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(status: ForgotPasswordStatus.sent),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits [loading, failure] when sending fails',
    setUp: () => when(
      () => sendPasswordReset(any()),
    ).thenThrow(const NetworkFailure('No connection. Try again.')),
    build: () => ForgotPasswordCubit(sendPasswordReset),
    act: (cubit) => cubit.sendLink('a@b.co'),
    expect: () => const [
      ForgotPasswordState(status: ForgotPasswordStatus.loading),
      ForgotPasswordState(
        status: ForgotPasswordStatus.failure,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );
}
