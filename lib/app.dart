import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'features/appearance/domain/entities/appearance.dart';
import 'features/appearance/presentation/cubit/appearance_cubit.dart';
import 'features/appearance/presentation/cubit/appearance_state.dart';

class StudyBuddyApp extends StatelessWidget {
  const StudyBuddyApp({super.key, required this.router, this.appearanceCubit});

  final GoRouter router;

  /// App-wide theme and pictures (F4). Null in tests: default theme.
  final AppearanceCubit? appearanceCubit;

  @override
  Widget build(BuildContext context) {
    final cubit = appearanceCubit;
    if (cubit == null) return _app(const Appearance());
    return BlocProvider.value(
      value: cubit,
      child: BlocBuilder<AppearanceCubit, AppearanceState>(
        buildWhen: (previous, current) =>
            previous.appearance.colorValue != current.appearance.colorValue ||
            previous.appearance.mode != current.appearance.mode,
        builder: (context, state) => _app(state.appearance),
      ),
    );
  }

  Widget _app(Appearance appearance) {
    final seed = Color(appearance.colorValue);
    return MaterialApp.router(
      title: 'StudyBuddy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(seed, Brightness.light),
      darkTheme: AppTheme.build(seed, Brightness.dark),
      themeMode: switch (appearance.mode) {
        AppearanceMode.light => ThemeMode.light,
        AppearanceMode.dark => ThemeMode.dark,
        AppearanceMode.system => ThemeMode.system,
      },
      routerConfig: router,
    );
  }
}
