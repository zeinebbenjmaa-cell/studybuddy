import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/friendly_header.dart';
import '../../../../core/widgets/show_message.dart';
import '../cubit/forgot_password_cubit.dart';
import '../cubit/forgot_password_state.dart';
import '../../../../core/widgets/field_label.dart';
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
    final navigator = Navigator.of(context);
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listener: (context, state) {
        if (state.status == ForgotPasswordStatus.failure) {
          showMessageSnackBar(context, state.errorMessage ?? '');
        }
      },
      builder: (context, state) => Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            FriendlyHeader(
              title: 'No worries',
              subtitle: "Enter your email and we'll send you a reset link.",
              icon: Icons.key_rounded,
              onBack: navigator.canPop() ? navigator.pop : null,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FieldLabel('Email'),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      hintText: 'you@university.edu',
                    ),
                  ),
                  const SizedBox(height: 28),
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
          ],
        ),
      ),
    );
  }
}
