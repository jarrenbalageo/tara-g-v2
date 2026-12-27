import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';

class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.submitting,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return FilledButton(
      onPressed: submitting ? null : onPressed,
      child: submitting
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.inkMuted,
              ),
            )
          : Text(label),
    );
  }
}
