import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_view.dart';

import '../../../../helpers/cubit_mocks.dart';

void main() {
  late MockLoginCubit cubit;

  setUp(() => cubit = MockLoginCubit());

  Future<void> pumpView(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<LoginCubit>.value(
            value: cubit,
            child: const LoginView(),
          ),
        ),
      );

  testWidgets(
      'shows a progress indicator and disables the button while loading', (
    tester,
  ) async {
    when(
      () => cubit.state,
    ).thenReturn(const LoginState(status: LoginStatus.loading));

    await pumpView(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('shows the error message in a snackbar on failure', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.fromIterable(const [
        LoginState(status: LoginStatus.loading),
        LoginState(
          status: LoginStatus.failure,
          errorMessage: 'Wrong email or password',
        ),
      ]),
      initialState: const LoginState(),
    );

    await pumpView(tester);
    await tester.pump();

    expect(find.text('Wrong email or password'), findsOneWidget);
  });
}
