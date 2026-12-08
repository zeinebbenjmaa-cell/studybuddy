import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'features/appearance/presentation/cubit/appearance_cubit.dart';
import 'features/auth/domain/usecases/watch_auth_state.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // App Check must be active before any AI call (.agents/rules/firebase.md).
  // Debug providers in development; register the debug token printed in the
  // console under Firebase console → App Check → Manage debug tokens.
  // TODO(developer): before a web release, create a reCAPTCHA key and pass
  // `providerWeb: ReCaptchaV3Provider('<site key>')`.
  await FirebaseAppCheck.instance.activate(
    providerWeb: kDebugMode ? WebDebugProvider() : null,
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleDeviceCheckProvider(),
  );

  await initDependencies();

  // Wait until Firebase has restored any saved session, so a returning user
  // opens straight on /subjects without seeing /login (F1 AC7).
  await sl<WatchAuthState>()().first;

  runApp(
    StudyBuddyApp(
      router: sl<GoRouter>(),
      appearanceCubit: sl<AppearanceCubit>()..start(),
    ),
  );
}
