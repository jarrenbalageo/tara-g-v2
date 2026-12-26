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
      if (row != null) return OnboardingDraftModel.fromRow(row).normalized();
      if (await _local.hasCompleted()) {
        return const OnboardingDraft(
          currentStep: 4,
          categories: [],
          difficulties: [],
          completedLocally: true,
        );
      }
      return OnboardingDraft.initial().normalized();
    } catch (error, stackTrace) {
      debugPrint('OnboardingRepositoryImpl.load: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load onboarding draft',
      );
    }
  }

  @override
  Future<bool> hasDraft() async {
    try {
      return await _local.read() != null;
    } catch (error, stackTrace) {
      debugPrint('OnboardingRepositoryImpl.hasDraft: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not load onboarding draft',
      );
    }
  }

  @override
  Future<void> save(OnboardingDraft draft) async {
    try {
      final normalized = draft.normalized();
      await _local.upsert(OnboardingDraftModel.toCompanion(normalized));
      if (normalized.completedLocally) await _local.markCompleted();
    } catch (error, stackTrace) {
      debugPrint('OnboardingRepositoryImpl.save: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not save onboarding draft',
      );
    }
  }

  @override
  Future<void> clear() async {
    try {
      final row = await _local.read();
      if (row != null && row.completedLocally != 0) {
        await _local.markCompleted();
      }
      await _local.clear();
    } catch (error, stackTrace) {
      debugPrint('OnboardingRepositoryImpl.clear: $error\n$stackTrace');
      throw const Failure(
        code: 'server_error',
        message: 'Could not clear onboarding draft',
      );
    }
  }
}
