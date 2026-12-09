import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/friendly_header.dart';
import '../../../../core/widgets/show_message.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';
import '../widgets/auth_footer_link.dart';
import '../../../../core/widgets/field_label.dart';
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
    void toLogin() => context.go(AppRoutes.login);
    return BlocConsumer<RegisterCubit, RegisterState>(
      listener: _onStateChanged,
      builder: (context, state) => Scaffold(
        bottomNavigationBar: AuthFooterLink(
          question: 'Already have an account?',
          action: 'Sign in',
          onPressed: toLogin,
        ),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            FriendlyHeader(
              title: 'Join StudyBuddy',
              subtitle: "Create your account in a minute. It's free.",
              icon: Icons.school_outlined,
              onBack: toLogin,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: _RegisterFields(
                state: state,
                name: _name,
                email: _email,
                password: _password,
                confirm: _confirm,
                onSubmit: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegisterFields extends StatelessWidget {
  const _RegisterFields({
    required this.state,
    required this.name,
    required this.email,
    required this.password,
    required this.confirm,
    required this.onSubmit,
  });

  final RegisterState state;
  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController confirm;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FieldLabel('Name'),
        TextField(
          controller: name,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: 'Your full name',
            errorText: state.nameError,
          ),
        ),
        const SizedBox(height: 20),
        const FieldLabel('Email'),
        TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            hintText: 'you@university.edu',
            errorText: state.emailError,
          ),
        ),
        const SizedBox(height: 20),
        PasswordField(
          controller: password,
          label: 'Password',
          hint: 'Create a password',
          errorText: state.passwordError,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 20),
        PasswordField(
          controller: confirm,
          label: 'Confirm password',
          hint: 'Re-enter your password',
          errorText: state.confirmPasswordError,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onSubmit(),
        ),
        const SizedBox(height: 28),
        LoadingButton(
          label: 'Create account',
          loading: state.status == RegisterStatus.loading,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}
