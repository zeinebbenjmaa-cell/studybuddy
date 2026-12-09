import 'package:go_router/go_router.dart';

import '../../features/appearance/presentation/pages/appearance_page.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/notes/presentation/pages/note_editor_page.dart';
import '../../features/notes/presentation/pages/subject_notes_page.dart';
import '../../features/study_tools/presentation/pages/study_hub_page.dart';
import '../../features/subjects/presentation/pages/subjects_page.dart';
import 'app_routes.dart';
import 'auth_state_listenable.dart';

/// Builds the app router.
///
/// Signed out → any protected route redirects to `/login`.
/// Signed in → `/login` and `/register` redirect to `/subjects`.
GoRouter createAppRouter({
  required GetCurrentUser getCurrentUser,
  required WatchAuthState watchAuthState,
}) {
  return GoRouter(
    initialLocation: AppRoutes.subjects,
    refreshListenable: AuthStateListenable(watchAuthState()),
    redirect: (context, state) {
      final signedIn = getCurrentUser() != null;
      final location = state.matchedLocation;
      if (!signedIn && !AppRoutes.public.contains(location)) {
        return AppRoutes.login;
      }
      if (signedIn &&
          (location == AppRoutes.login || location == AppRoutes.register)) {
        return AppRoutes.subjects;
      }
      return null;
    },
    routes: [
      // The bare address opens Home (or sign-in, via the redirect above).
      GoRoute(
        path: '/',
        redirect: (context, state) => AppRoutes.subjects,
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.subjects,
        builder: (context, state) => const SubjectsPage(),
        routes: [
          GoRoute(
            path: ':subjectId',
            builder: (context, state) => SubjectNotesPage(
              subjectId: state.pathParameters['subjectId']!,
              subjectName: state.extra as String?,
            ),
            routes: [
              GoRoute(
                path: 'notes/new',
                builder: (context, state) => NoteEditorPage(
                  subjectId: state.pathParameters['subjectId']!,
                ),
              ),
              GoRoute(
                path: 'notes/:noteId',
                builder: (context, state) => NoteEditorPage(
                  subjectId: state.pathParameters['subjectId']!,
                  noteId: state.pathParameters['noteId'],
                ),
                routes: [
                  GoRoute(
                    path: 'study',
                    builder: (context, state) => StudyHubPage(
                      subjectId: state.pathParameters['subjectId']!,
                      noteId: state.pathParameters['noteId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfilePage(),
        routes: [
          GoRoute(
            path: 'appearance',
            builder: (context, state) => const AppearancePage(),
          ),
        ],
      ),
    ],
  );
}
