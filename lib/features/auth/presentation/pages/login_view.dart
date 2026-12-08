import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/friendly_header.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';
import '../../../../core/widgets/show_message.dart';
import '../widgets/loading_button.dart';
import '../widgets/password_field.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() => context.read<LoginCubit>().signIn(
        email: _email.text,
        password: _password.text,
      );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state.status == LoginStatus.failure) {
          showMessageSnackBar(context, state.errorMessage ?? '');
        } else if (state.status == LoginStatus.success) {
          context.go(AppRoutes.subjects);
        }
      },
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const FriendlyHeader(
                title: 'Hey, welcome back',
                subtitle: "Sign in and let's pick up where you left off.",
              ),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _password,
                label: 'Password',
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 24),
              LoadingButton(
                label: 'Sign in',
                loading: state.status == LoginStatus.loading,
                onPressed: _submit,
              ),
              TextButton(
                onPressed: () => context.push(AppRoutes.forgotPassword),
                child: const Text('Forgot password?'),
              ),
              TextButton(
                onPressed: () => context.go(AppRoutes.register),
                child: const Text('Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
