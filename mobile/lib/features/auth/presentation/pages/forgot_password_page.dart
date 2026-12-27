import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tarag/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:tarag/features/auth/presentation/widgets/auth_header.dart';
import 'package:tarag/features/auth/presentation/widgets/auth_submit_button.dart';
import 'package:tarag/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:tarag/l10n/app_localizations.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _email = TextEditingController();
  var _submitted = false;
  var _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _submitted = true;
      _sent = false;
    });
    context.read<AuthBloc>().add(
      AuthForgotPasswordSubmitted(email: _email.text.trim()),
    );
  }

  String _errorText(Failure failure, AppLocalizations l10n) {
    if (failure.code == 'rate_limited') return l10n.tooManyAttempts;
    if (failure.code == 'offline') return l10n.offline;
    if (failure.code == 'timeout') return l10n.requestTimedOut;
    final fieldMessages = [
      for (final messages in failure.fields.values) ...messages,
    ];
    if (fieldMessages.isNotEmpty) return fieldMessages.join('\n');
    return failure.message;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = TaragColors.of(context);
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          _submitted &&
          previous.status == AuthStatus.submitting &&
          current.status == AuthStatus.unauthenticated,
      listener: (context, state) {
        setState(() {
          _sent = true;
          _submitted = false;
        });
        Navigator.of(context).pushNamed(
          AppRouter.resetPassword,
          arguments: _email.text.trim(),
        );
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final submitting = state.status == AuthStatus.submitting;
          final failure = _submitted && state.status == AuthStatus.failure
              ? state.failure
              : null;
          final error = failure == null ? null : _errorText(failure, l10n);
          return Scaffold(
            backgroundColor: colors.bg,
            appBar: AppBar(),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  AuthHeader(
                    primary: l10n.forgotTitlePrimary,
                    secondary: l10n.forgotTitleSecondary,
                  ),
                  const SizedBox(height: 24),
                  AuthTextField(
                    controller: _email,
                    label: l10n.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    enabled: !submitting,
                  ),
                  if (_sent) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.resetSent,
                      style: TextStyle(color: colors.inkMuted),
                    ),
                  ],
                  const SizedBox(height: 12),
                  AuthErrorBanner(message: error),
                  const SizedBox(height: 24),
                  AuthSubmitButton(
                    label: l10n.sendReset,
                    submitting: submitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
