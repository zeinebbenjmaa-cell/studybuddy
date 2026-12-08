import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../appearance/presentation/cubit/appearance_cubit.dart';
import '../../../appearance/presentation/cubit/appearance_state.dart';
import '../cubit/profile_cubit.dart';
import 'profile_view.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileCubit>()..load(),
      child: BlocBuilder<AppearanceCubit, AppearanceState>(
        buildWhen: (previous, current) =>
            previous.appearance.photo != current.appearance.photo,
        builder: (context, state) => ProfileView(photo: state.appearance.photo),
      ),
    );
  }
}
