import 'package:material_ui/material_ui.dart';

class OnboardingRidgelineInputs {
  const OnboardingRidgelineInputs({
    required this.step,
    required this.isDark,
    required this.reducedMotion,
  });

  final double step;
  final bool isDark;
  final bool reducedMotion;

  factory OnboardingRidgelineInputs.from({
    required int currentStep,
    required Brightness brightness,
    required bool disableAnimations,
  }) {
    final clamped = currentStep < 1 ? 1 : (currentStep > 3 ? 3 : currentStep);
    return OnboardingRidgelineInputs(
      step: clamped.toDouble(),
      isDark: brightness == Brightness.dark,
      reducedMotion: disableAnimations,
    );
  }
}
