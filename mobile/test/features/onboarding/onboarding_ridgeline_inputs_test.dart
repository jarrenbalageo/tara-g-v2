import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/features/onboarding/presentation/rive/onboarding_ridgeline_inputs.dart';

void main() {
  test('maps step 1 light motion', () {
    final inputs = OnboardingRidgelineInputs.from(
      currentStep: 1,
      brightness: Brightness.light,
      disableAnimations: false,
    );
    expect(inputs.step, 1);
    expect(inputs.isDark, isFalse);
    expect(inputs.reducedMotion, isFalse);
  });

  test('clamps step 4 to 3 and maps dark reduced motion', () {
    final inputs = OnboardingRidgelineInputs.from(
      currentStep: 4,
      brightness: Brightness.dark,
      disableAnimations: true,
    );
    expect(inputs.step, 3);
    expect(inputs.isDark, isTrue);
    expect(inputs.reducedMotion, isTrue);
  });

  test('clamps step 0 to 1', () {
    final inputs = OnboardingRidgelineInputs.from(
      currentStep: 0,
      brightness: Brightness.light,
      disableAnimations: false,
    );
    expect(inputs.step, 1);
  });
}
