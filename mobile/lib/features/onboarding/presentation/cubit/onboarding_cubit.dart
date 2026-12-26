import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/onboarding/domain/entities/onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/load_onboarding_draft.dart';
import 'package:tarag/features/onboarding/domain/usecases/save_onboarding_draft.dart';
import 'package:tarag/features/onboarding/presentation/cubit/onboarding_state.dart';

export 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({
    required this._loadDraft,
    required this._saveDraft,
  }) : super(
          OnboardingState(
            draft: OnboardingDraft.initial(),
            loading: false,
            handedOff: false,
          ),
        );

  final LoadOnboardingDraft _loadDraft;
  final SaveOnboardingDraft _saveDraft;
  bool _trusted = false;
  Future<void> _writes = Future.value();

  void adopt(OnboardingDraft draft) {
    _trusted = true;
    emit(state.copyWith(draft: draft.normalized()));
  }

  Future<void> restore() async {
    emit(state.copyWith(loading: true, clearFailure: true));
    try {
      final draft = (await _loadDraft()).normalized();
      if (isClosed) return;
      if (state.handedOff) {
        emit(state.copyWith(loading: false));
        return;
      }
      _trusted = true;
      emit(
        OnboardingState(
          draft: draft,
          loading: false,
          handedOff: draft.completedLocally,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: failure));
    }
  }

  Future<void> next() {
    if (state.loading) return Future.value();
    return _enqueue(() async {
      final step = state.draft.currentStep;
      if (step >= 3) {
        await _persist(
          state.draft.copyWith(currentStep: 4, completedLocally: true),
          handedOff: true,
        );
        return;
      }
      await _persist(state.draft.copyWith(currentStep: step + 1));
    });
  }

  Future<void> back() {
    if (state.loading) return Future.value();
    return _enqueue(() async {
      final step = state.draft.currentStep;
      final previous = step <= 1 ? 1 : step - 1;
      await _persist(state.draft.copyWith(currentStep: previous));
    });
  }

  Future<void> skip() {
    if (state.loading) return Future.value();
    return _enqueue(
      () => _persist(
        state.draft.copyWith(completedLocally: true),
        handedOff: true,
      ),
    );
  }

  Future<void> toggleCategory(String category) {
    if (state.loading) return Future.value();
    return _enqueue(
      () => _persist(
        state.draft.copyWith(
          categories: _toggled(state.draft.categories, category),
        ),
      ),
    );
  }

  Future<void> toggleDifficulty(String difficulty) {
    if (state.loading) return Future.value();
    return _enqueue(
      () => _persist(
        state.draft.copyWith(
          difficulties: _toggled(state.draft.difficulties, difficulty),
        ),
      ),
    );
  }

  Future<void> setHomeRegion(String? region) {
    if (state.loading) return Future.value();
    return _enqueue(() {
      if (region == null) {
        return _persist(state.draft.copyWith(clearHomeRegion: true));
      }
      return _persist(state.draft.copyWith(homeRegion: region));
    });
  }

  Future<void> skipRegion() {
    if (state.loading) return Future.value();
    return _enqueue(
      () => _persist(state.draft.copyWith(clearHomeRegion: true)),
    );
  }

  Future<void> _enqueue(Future<void> Function() op) {
    final previous = _writes;
    final done = Completer<void>();
    _writes = done.future;
    return () async {
      try {
        await previous;
        await op();
      } finally {
        done.complete();
      }
    }();
  }

  Future<void> _persist(OnboardingDraft draft, {bool handedOff = false}) async {
    if (isClosed || !_trusted) return;
    try {
      await _saveDraft(draft);
      if (isClosed) return;
      emit(
        state.copyWith(
          draft: draft,
          clearFailure: true,
          handedOff: handedOff || state.handedOff,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(failure: failure));
    }
  }

  List<String> _toggled(List<String> values, String value) {
    final next = List<String>.from(values);
    if (!next.remove(value)) next.add(value);
    return next;
  }
}
