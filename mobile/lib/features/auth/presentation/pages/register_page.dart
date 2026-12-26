import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tarag/features/auth/presentation/pages/consent_page.dart';
import 'package:tarag/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:tarag/l10n/app_localizations.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _displayName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  var _obscurePassword = true;
  var _obscureConfirmation = true;
  String? _confirmationError;

  @override
  void dispose() {
    _displayName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _continue() {
    final l10n = AppLocalizations.of(context);
    if (_password.text != _confirmation.text) {
      setState(() => _confirmationError = l10n.passwordsDoNotMatch);
      return;
    }
    setState(() => _confirmationError = null);
    Navigator.of(context).pushNamed(
      AppRouter.consent,
      arguments: RegisterDraft(
        displayName: _displayName.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = TaragColors.of(context);
    final submitting =
        context.watch<AuthBloc>().state.status == AuthStatus.submitting;
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.register)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AuthTextField(
              controller: _displayName,
              label: l10n.displayName,
              textInputAction: TextInputAction.next,
              enabled: !submitting,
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
              controller: _password,
              label: l10n.password,
              obscureText: _obscurePassword,
              onToggleObscure: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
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
            const SizedBox(height: 24),
            FilledButton(
              onPressed: submitting ? null : _continue,
              child: Text(l10n.continueLabel),
            ),
          ],
        ),
      ),
    );
  }
}
