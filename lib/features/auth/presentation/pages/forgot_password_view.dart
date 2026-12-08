import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/forgot_password_cubit.dart';
import '../cubit/forgot_password_state.dart';
import '../../../../core/widgets/friendly_header.dart';
import '../../../../core/widgets/show_message.dart';
import '../widgets/loading_button.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() => context.read<ForgotPasswordCubit>().sendLink(_email.text);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listener: (context, state) {
        if (state.status == ForgotPasswordStatus.failure) {
          showMessageSnackBar(context, state.errorMessage ?? '');
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Forgot password')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const FriendlyHeader(
              title: 'No worries',
              subtitle: "Enter your email and we'll send you a reset link.",
              icon: Icons.key_rounded,
            ),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 24),
            LoadingButton(
              label: 'Send link',
              loading: state.status == ForgotPasswordStatus.loading,
              onPressed: _submit,
            ),
            if (state.status == ForgotPasswordStatus.sent) ...[
              const SizedBox(height: 24),
              const Text(
                'If an account exists, a reset email was sent',
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
