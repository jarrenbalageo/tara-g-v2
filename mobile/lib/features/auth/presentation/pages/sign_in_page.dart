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

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _obscurePassword = true;
  var _submitted = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _submitted = true);
    context.read<AuthBloc>().add(
      AuthSignInSubmitted(
        email: _email.text.trim(),
        password: _password.text,
      ),
    );
  }

  String _errorText(Failure failure, AppLocalizations l10n) {
    if (failure.code == 'rate_limited') return l10n.tooManyAttempts;
    if (failure.code == 'unauthenticated') return l10n.invalidCredentials;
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
          current.status == AuthStatus.authenticated &&
          previous.status != AuthStatus.authenticated,
      listener: (context, state) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRouter.home,
          (_) => false,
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
                    primary: l10n.signInTitlePrimary,
                    secondary: l10n.signInTitleSecondary,
                  ),
                  const SizedBox(height: 24),
                  AuthTextField(
                    controller: _email,
                    label: l10n.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: !submitting,
                  ),
                  const SizedBox(height: 12),
                  AuthTextField(
                    controller: _password,
                    label: l10n.password,
                    obscureText: _obscurePassword,
                    onToggleObscure: () => setState(
                      () => _obscurePassword = !_obscurePassword,
                    ),
                    textInputAction: TextInputAction.done,
                    enabled: !submitting,
                  ),
                  const SizedBox(height: 12),
                  AuthErrorBanner(message: error),
                  const SizedBox(height: 24),
                  AuthSubmitButton(
                    label: l10n.signIn,
                    submitting: submitting,
                    onPressed: _submit,
                  ),
                  TextButton(
                    onPressed: submitting
                        ? null
                        : () {
                            setState(() => _submitted = false);
                            Navigator.of(context).pushNamed(
                              AppRouter.forgotPassword,
                            );
                          },
                    child: Text(l10n.forgotPassword),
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
