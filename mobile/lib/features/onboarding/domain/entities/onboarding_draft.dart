class OnboardingDraft {
  const OnboardingDraft({
    required this.currentStep,
    required this.categories,
    required this.difficulties,
    required this.completedLocally,
    this.homeRegion,
  });

  factory OnboardingDraft.initial() => const OnboardingDraft(
        currentStep: 1,
        categories: [],
        difficulties: [],
        completedLocally: false,
      );

  final int currentStep;
  final List<String> categories;
  final List<String> difficulties;
  final String? homeRegion;
  final bool completedLocally;

  OnboardingDraft copyWith({
    int? currentStep,
    List<String>? categories,
    List<String>? difficulties,
    String? homeRegion,
    bool clearHomeRegion = false,
    bool? completedLocally,
  }) {
    return OnboardingDraft(
      currentStep: currentStep ?? this.currentStep,
      categories: categories ?? this.categories,
      difficulties: difficulties ?? this.difficulties,
      homeRegion: clearHomeRegion ? null : (homeRegion ?? this.homeRegion),
      completedLocally: completedLocally ?? this.completedLocally,
    );
  }

  OnboardingDraft normalized() {
    final step = currentStep < 1 || currentStep > 4 ? 1 : currentStep;
    return copyWith(currentStep: step);
  }
}