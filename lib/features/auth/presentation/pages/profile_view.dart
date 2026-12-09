import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../../../../core/widgets/show_message.dart';
import '../widgets/profile_form.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key, this.photo});

  /// Profile photo from the app-wide appearance (F4).
  final Uint8List? photo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), centerTitle: true),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          switch (state.status) {
            case ProfileStatus.saved:
              showMessageSnackBar(context, 'Saved');
            case ProfileStatus.failure when state.user != null:
              showMessageSnackBar(context, state.errorMessage ?? '');
            case ProfileStatus.signedOut:
              context.go(AppRoutes.login);
            default:
              break;
          }
        },
        builder: (context, state) {
          final user = state.user;
          if (user != null) {
            final cubit = context.read<ProfileCubit>();
            return ProfileForm(
              user: user,
              saving: state.status == ProfileStatus.saving,
              onSave: cubit.save,
              onSignOut: cubit.signOut,
              photo: photo,
              onOpenAppearance: () => context.push(AppRoutes.appearance),
            );
          }
          if (state.status == ProfileStatus.failure) {
            return _LoadError(
              message: state.errorMessage ?? '',
              onRetry: context.read<ProfileCubit>().load,
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
