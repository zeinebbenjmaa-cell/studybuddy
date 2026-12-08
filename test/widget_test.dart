import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/app.dart';
import 'package:studybuddy/core/di/injection.dart';
import 'package:studybuddy/core/router/app_router.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';

import 'helpers/cubit_mocks.dart';
import 'helpers/mocks.dart';

void main() {
  tearDown(() => sl.reset());

  testWidgets('a signed-out user lands on the sign-in screen', (tester) async {
    final repository = MockAuthRepository();
    when(() => repository.currentUser()).thenReturn(null);
    when(
      () => repository.authStateChanges(),
    ).thenAnswer((_) => const Stream.empty());
    final loginCubit = MockLoginCubit();
    when(() => loginCubit.state).thenReturn(const LoginState());
    sl.registerFactory<LoginCubit>(() => loginCubit);

    await tester.pumpWidget(
      StudyBuddyApp(
        router: createAppRouter(
          getCurrentUser: GetCurrentUser(repository),
          watchAuthState: WatchAuthState(repository),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Create an account'), findsOneWidget);
  });
}
