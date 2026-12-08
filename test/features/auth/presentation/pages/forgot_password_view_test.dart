import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/forgot_password_view.dart';

import '../../../../helpers/cubit_mocks.dart';

void main() {
  late MockForgotPasswordCubit cubit;

  setUp(() => cubit = MockForgotPasswordCubit());

  Future<void> pumpView(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<ForgotPasswordCubit>.value(
            value: cubit,
            child: const ForgotPasswordView(),
          ),
        ),
      );

  testWidgets('shows a progress indicator while loading', (tester) async {
    when(() => cubit.state).thenReturn(
      const ForgotPasswordState(status: ForgotPasswordStatus.loading),
    );

    await pumpView(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the neutral confirmation once sent', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const ForgotPasswordState(status: ForgotPasswordStatus.sent));

    await pumpView(tester);

    expect(
      find.text('If an account exists, a reset email was sent'),
      findsOneWidget,
    );
  });

  testWidgets('shows the error message in a snackbar on failure', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.fromIterable(const [
        ForgotPasswordState(
          status: ForgotPasswordStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ]),
      initialState: const ForgotPasswordState(),
    );

    await pumpView(tester);
    await tester.pump();

    expect(find.text('No connection. Try again.'), findsOneWidget);
  });
}
