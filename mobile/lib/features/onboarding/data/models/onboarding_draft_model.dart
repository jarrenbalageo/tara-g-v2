import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';

class OnboardingDraftModel {
  const OnboardingDraftModel._();

  static OnboardingDraft fromRow(OnboardingDraftData row) {
    return OnboardingDraft(
      currentStep: row.currentStep,
      categories: _decodeList(row.categories),
      difficulties: _decodeList(row.difficulties),
      homeRegion: row.homeRegion,
      completedLocally: row.completedLocally != 0,
    );
  }

  static OnboardingDraftsCompanion toCompanion(OnboardingDraft draft) {
    return OnboardingDraftsCompanion.insert(
      id: 'local',
      currentStep: draft.currentStep,
      categories: jsonEncode(draft.categories),
      difficulties: jsonEncode(draft.difficulties),
      homeRegion: Value(draft.homeRegion),
      completedLocally: Value(draft.completedLocally ? 1 : 0),
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );
  }

  static List<String> _decodeList(String raw) =>
      List<String>.from(jsonDecode(raw) as List);
}
