import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:tarag/l10n/app_localizations.dart';

class RegisterDraft {
  const RegisterDraft({
    required this.displayName,
    required this.email,
    required this.password,
  });

  final String displayName;
  final String email;
  final String password;
}

class ConsentPage extends StatefulWidget {
  const ConsentPage({super.key, required this.draft});

  final RegisterDraft draft;

  @override
  State<ConsentPage> createState() => _ConsentPageState();
}

class _ConsentPageState extends State<ConsentPage> {
  var _acceptedTerms = false;
  var _submitted = false;

  void _agree() {
    if (!_acceptedTerms) return;
    setState(() => _submitted = true);
    context.read<AuthBloc>().add(
      AuthRegisterSubmitted(
        displayName: widget.draft.displayName,
        email: widget.draft.email,
        password: widget.draft.password,
      ),
    );
  }

  String? _errorText(Failure failure, AppLocalizations l10n) {
    if (failure.code == 'rate_limited') return l10n.tooManyAttempts;
    if (failure.code == 'offline') return l10n.offline;
    if (failure.code == 'timeout') return l10n.requestTimedOut;
    final fieldMessages = [
      for (final messages in failure.fields.values) ...messages,
    ];
    final duplicate = failure.message == l10n.couldNotCreateAccount ||
        fieldMessages.contains(l10n.couldNotCreateAccount);
    if (!duplicate && fieldMessages.isNotEmpty) {
      return fieldMessages.join('\n');
    }
    return l10n.couldNotCreateAccount;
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
          return Scaffold(
            backgroundColor: colors.bg,
            appBar: AppBar(title: Text(l10n.consentTitle)),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.consentBody,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRouter.privacy),
                      child: Text(l10n.privacyNotice),
                    ),
                    CheckboxListTile(
                      value: _acceptedTerms,
                      onChanged: submitting
                          ? null
                          : (value) => setState(
                              () => _acceptedTerms = value ?? false,
                            ),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.acceptTerms,
                        style: TextStyle(color: colors.text),
                      ),
                    ),
                    if (_submitted &&
                        state.status == AuthStatus.failure &&
                        state.failure != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _errorText(state.failure!, l10n)!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const Spacer(),
                    FilledButton(
                      onPressed: submitting || !_acceptedTerms ? null : _agree,
                      child: Text(l10n.agreeConsent),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: submitting ? null : () {},
                      child: Text(l10n.declineConsent),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
