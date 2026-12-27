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

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, required this.email});

  final String email;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  late final TextEditingController _email;
  final _token = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  var _obscurePassword = true;
  var _obscureConfirmation = true;
  var _submitted = false;
  String? _confirmationError;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _email.dispose();
    _token.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    if (_password.text != _confirmation.text) {
      setState(() => _confirmationError = l10n.passwordsDoNotMatch);
      return;
    }
    setState(() {
      _confirmationError = null;
      _submitted = true;
    });
    context.read<AuthBloc>().add(
      AuthResetPasswordSubmitted(
        email: _email.text.trim(),
        token: _token.text.trim(),
        password: _password.text,
      ),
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
    if (failure.message.isNotEmpty) return failure.message;
    return l10n.couldNotResetPassword;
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
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRouter.signIn,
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
                    primary: l10n.resetTitlePrimary,
                    secondary: l10n.resetTitleSecondary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.resetSent,
                    style: TextStyle(color: colors.inkMuted),
                  ),
                  const SizedBox(height: 12),
                  AuthTextField(
                    controller: _email,
                    label: l10n.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    enabled: !submitting,
                  ),
                  const SizedBox(height: 12),
                  AuthTextField(
                    controller: _token,
                    label: l10n.token,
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
                    textInputAction: TextInputAction.next,
                    enabled: !submitting,
                  ),
                  const SizedBox(height: 12),
                  AuthTextField(
                    controller: _confirmation,
                    label: l10n.passwordConfirmation,
                    errorText: _confirmationError,
                    obscureText: _obscureConfirmation,
                    onToggleObscure: () => setState(
                      () => _obscureConfirmation = !_obscureConfirmation,
                    ),
                    textInputAction: TextInputAction.done,
                    enabled: !submitting,
                  ),
                  const SizedBox(height: 12),
                  AuthErrorBanner(message: error),
                  const SizedBox(height: 24),
                  AuthSubmitButton(
                    label: l10n.resetPassword,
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
