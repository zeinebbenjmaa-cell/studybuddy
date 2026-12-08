import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../appearance/presentation/cubit/appearance_cubit.dart';
import '../../../appearance/presentation/cubit/appearance_state.dart';
import '../../../auth/domain/usecases/get_current_user.dart';
import '../cubit/subjects_cubit.dart';
import 'subjects_view.dart';

class SubjectsPage extends StatefulWidget {
  const SubjectsPage({super.key});

  @override
  State<SubjectsPage> createState() => _SubjectsPageState();
}

class _SubjectsPageState extends State<SubjectsPage> {
  String _userName = _currentName();

  static String _currentName() => sl<GetCurrentUser>()()?.displayName ?? '';

  /// Re-reads the name when the user comes back from the profile, so
  /// "Hi {name}" shows a name changed there (F1 AC11).
  Future<void> _openProfile() async {
    await context.push(AppRoutes.profile);
    if (!mounted) return;
    setState(() => _userName = _currentName());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SubjectsCubit>()..start(),
      child: BlocBuilder<AppearanceCubit, AppearanceState>(
        buildWhen: (previous, current) =>
            previous.appearance.photo != current.appearance.photo ||
            previous.appearance.banner != current.appearance.banner,
        builder: (context, state) => SubjectsView(
          userName: _userName,
          photo: state.appearance.photo,
          banner: state.appearance.banner,
          onOpenProfile: _openProfile,
        ),
      ),
    );
  }
}
