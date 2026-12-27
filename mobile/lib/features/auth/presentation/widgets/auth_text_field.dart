import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/l10n/app_localizations.dart';

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    this.errorText,
    this.obscureText = false,
    this.onToggleObscure,
    this.keyboardType,
    this.textInputAction,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final hasError = errorText != null;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: colors.border),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: colors.statusError, width: 1.5),
    );
    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      style: TextStyle(color: colors.text, fontSize: 16, height: 1.5),
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        filled: true,
        fillColor: colors.surface,
        labelStyle: TextStyle(color: colors.inkMuted),
        floatingLabelStyle: TextStyle(
          color: hasError ? colors.statusError : colors.ink,
        ),
        errorStyle: TextStyle(
          color: colors.statusError,
          fontSize: 12,
          height: 16 / 12,
        ),
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.accentInk, width: 1.5),
        ),
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
        suffixIcon: _suffix(colors, l10n, hasError),
      ),
    );
  }

  Widget? _suffix(TaragColors colors, AppLocalizations l10n, bool hasError) {
    final toggle = onToggleObscure == null
        ? null
        : IconButton(
            onPressed: onToggleObscure,
            tooltip: obscureText ? l10n.showPassword : l10n.hidePassword,
            icon: Icon(
              obscureText ? Icons.visibility : Icons.visibility_off,
              color: colors.ink,
            ),
          );
    if (!hasError) return toggle;
    final errorIcon = Icon(
      Icons.error_outline,
      size: 20,
      color: colors.statusError,
    );
    if (toggle == null) return errorIcon;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [errorIcon, toggle],
    );
  }
}
