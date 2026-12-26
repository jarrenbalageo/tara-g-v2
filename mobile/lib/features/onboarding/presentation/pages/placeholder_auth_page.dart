import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/onboarding/presentation/widgets/onboarding_scene.dart';
import 'package:tarag/l10n/app_localizations.dart';

class PlaceholderAuthPage extends StatelessWidget {
  const PlaceholderAuthPage({super.key});

  static const _groundHeight = 176.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = TaragColors.of(context);
    final label = TextStyle(
      fontSize: 16,
      height: 1.5,
      fontWeight: FontWeight.w600,
      color: colors.onGround,
    );
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          OnboardingScene(
            step: 4,
            fromStep: 3,
            groundHeight: _groundHeight + MediaQuery.paddingOf(context).bottom,
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 56),
                Text(
                  l10n.appTitle,
                  style: TextStyle(
                    fontSize: 40,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.5,
                    color: colors.text,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: _groundHeight - 40,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(l10n.register, style: label),
                      Text(l10n.signIn, style: label),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
