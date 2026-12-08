import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/friendly_header.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';
import '../../../../core/widgets/show_message.dart';
import '../widgets/loading_button.dart';
import '../widgets/password_field.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() => context.read<RegisterCubit>().register(
        displayName: _name.text,
        email: _email.text,
        password: _password.text,
        confirmPassword: _confirm.text,
      );

  void _onStateChanged(BuildContext context, RegisterState state) {
    if (state.status == RegisterStatus.failure) {
      showMessageSnackBar(context, state.errorMessage ?? '');
    } else if (state.status == RegisterStatus.success) {
      context.go(AppRoutes.subjects);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
      listener: _onStateChanged,
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const FriendlyHeader(
                title: 'Join StudyBuddy',
                subtitle: "Create your account in a minute. It's free.",
                icon: Icons.emoji_people_rounded,
              ),
              TextField(
                controller: _name,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Name',
                  errorText: state.nameError,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Email',
                  errorText: state.emailError,
                ),
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _password,
                label: 'Password',
                errorText: state.passwordError,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _confirm,
                label: 'Confirm password',
                errorText: state.confirmPasswordError,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 24),
              LoadingButton(
                label: 'Create account',
                loading: state.status == RegisterStatus.loading,
                onPressed: _submit,
              ),
              TextButton(
                onPressed: () => context.go(AppRoutes.login),
                child: const Text('I already have an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
