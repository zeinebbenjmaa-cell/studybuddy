import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/register_view.dart';

import '../../../../helpers/cubit_mocks.dart';

void main() {
  late MockRegisterCubit cubit;

  setUp(() => cubit = MockRegisterCubit());

  Future<void> pumpView(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<RegisterCubit>.value(
            value: cubit,
            child: const RegisterView(),
          ),
        ),
      );

  testWidgets('shows a progress indicator while loading', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const RegisterState(status: RegisterStatus.loading));

    await pumpView(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows field errors', (tester) async {
    when(() => cubit.state).thenReturn(
      const RegisterState(nameError: 'Name must be 2 to 40 characters'),
    );

    await pumpView(tester);

    expect(find.text('Name must be 2 to 40 characters'), findsOneWidget);
  });

  testWidgets('shows the error message in a snackbar on failure', (
    tester,
  ) async {
    whenListen(
      cubit,
      Stream.fromIterable(const [
        RegisterState(
          status: RegisterStatus.failure,
          errorMessage: 'This email is already used',
        ),
      ]),
      initialState: const RegisterState(),
    );

    await pumpView(tester);
    await tester.pump();

    expect(find.text('This email is already used'), findsOneWidget);
  });
}
