import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_view.dart';

import '../../../../helpers/cubit_mocks.dart';

void main() {
  late MockProfileCubit cubit;
  const user = AppUser(id: '1', email: 'a@b.co', displayName: 'Amira');

  setUp(() => cubit = MockProfileCubit());

  Future<void> pumpView(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<ProfileCubit>.value(
            value: cubit,
            child: const ProfileView(),
          ),
        ),
      );

  testWidgets('shows a progress indicator while loading', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const ProfileState(status: ProfileStatus.loading));

    await pumpView(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the error with a retry button when loading fails', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const ProfileState(
        status: ProfileStatus.failure,
        errorMessage: 'You are signed out.',
      ),
    );
    when(() => cubit.load()).thenReturn(null);

    await pumpView(tester);
    await tester.tap(find.text('Retry'));

    expect(find.text('You are signed out.'), findsOneWidget);
    verify(() => cubit.load()).called(1);
  });

  testWidgets('shows the name and the read-only email when loaded', (
    tester,
  ) async {
    when(
      () => cubit.state,
    ).thenReturn(const ProfileState(status: ProfileStatus.loaded, user: user));

    await pumpView(tester);

    expect(find.text('Amira'), findsOneWidget);
    expect(find.text('a@b.co'), findsOneWidget);
  });
}
