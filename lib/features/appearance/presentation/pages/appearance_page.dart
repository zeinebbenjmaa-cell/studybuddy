import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../auth/domain/usecases/get_current_user.dart';
import 'appearance_view.dart';

/// Uses the app-wide `AppearanceCubit` provided above the router.
class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context) => AppearanceView(
        userName: sl<GetCurrentUser>()()?.displayName ?? '',
      );
}
