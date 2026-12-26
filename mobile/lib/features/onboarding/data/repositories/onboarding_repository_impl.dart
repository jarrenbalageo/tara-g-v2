import 'package:flutter/foundation.dart';

import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:tarag/features/onboarding/data/models/onboarding_draft_model.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._local);

  final OnboardingLocalDataSource _local;

  @override
  Future<OnboardingDraft> load() async {
    try {
      final row = await _local.read();
      if (row == null) return OnboardingDraft.initial().normalized();
      return OnboardingDraftModel.fromRow(row).normalized();
    } catch (error, stackTrace) {
      debugPrint('OnboardingRepositoryImpl.load: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load onboarding draft',
      );
    }
  }

  @override
  Future<void> save(OnboardingDraft draft) async {
    try {
      await _local.upsert(
        OnboardingDraftModel.toCompanion(draft.normalized()),
      );
    } catch (error, stackTrace) {
      debugPrint('OnboardingRepositoryImpl.save: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not save onboarding draft',
      );
    }
  }
}
