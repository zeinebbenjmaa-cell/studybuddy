import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/core/router/app_routes.dart';
import 'package:studybuddy/features/appearance/presentation/cubit/appearance_cubit.dart';
import 'package:studybuddy/features/appearance/presentation/cubit/appearance_state.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_view.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/subjects/presentation/pages/subjects_view.dart';

import '../../helpers/cubit_mocks.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late StreamController<AppUser?> authStates;
  late GoRouter router;
  late MockAppearanceCubit appearanceCubit;
  const user = AppUser(id: '1', email: 'a@b.co', displayName: 'Amira');

  setUp(() {
    repository = MockAuthRepository();
    authStates = StreamController<AppUser?>.broadcast();
    when(() => repository.authStateChanges())
        .thenAnswer((_) => authStates.stream);

    final loginCubit = MockLoginCubit();
    when(() => loginCubit.state).thenReturn(const LoginState());
    sl.registerFactory<LoginCubit>(() => loginCubit);

    final subjectsCubit = MockSubjectsCubit();
    when(
      () => subjectsCubit.state,
    ).thenReturn(const SubjectsState(status: SubjectsStatus.success));
    when(() => subjectsCubit.start()).thenAnswer((_) async {});
    sl.registerFactory<SubjectsCubit>(() => subjectsCubit);

    sl.registerFactory<GetCurrentUser>(() => GetCurrentUser(repository));
    appearanceCubit = MockAppearanceCubit();
    when(() => appearanceCubit.state).thenReturn(const AppearanceState());

    router = createAppRouter(
      getCurrentUser: GetCurrentUser(repository),
      watchAuthState: WatchAuthState(repository),
    );
  });

  tearDown(() async {
    await authStates.close();
    await sl.reset();
  });

  Future<void> pumpRouter(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<AppearanceCubit>.value(
        value: appearanceCubit,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('redirects a signed-out user from /subjects to /login', (
    tester,
  ) async {
    when(() => repository.currentUser()).thenReturn(null);

    await pumpRouter(tester);

    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('redirects a signed-out user from /profile to /login', (
    tester,
  ) async {
    when(() => repository.currentUser()).thenReturn(null);
    await pumpRouter(tester);

    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();

    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('opens a signed-in user on /subjects', (tester) async {
    when(() => repository.currentUser()).thenReturn(user);

    await pumpRouter(tester);

    expect(find.byType(SubjectsView), findsOneWidget);
  });

  testWidgets('redirects a signed-in user away from /login', (tester) async {
    when(() => repository.currentUser()).thenReturn(user);
    await pumpRouter(tester);

    router.go(AppRoutes.login);
    await tester.pumpAndSettle();

    expect(find.byType(SubjectsView), findsOneWidget);
  });

  testWidgets('moves to /login when the user signs out', (tester) async {
    when(() => repository.currentUser()).thenReturn(user);
    await pumpRouter(tester);

    when(() => repository.currentUser()).thenReturn(null);
    authStates.add(null);
    await tester.pumpAndSettle();

    expect(find.byType(LoginView), findsOneWidget);
  });
}
