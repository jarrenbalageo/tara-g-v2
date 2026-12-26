import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:tarag/l10n/app_localizations.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  static const _categories = [
    'peak',
    'trail',
    'camp',
    'viewpoint',
    'waterfall',
    'landmark',
  ];
  static const _difficulties = ['minor', 'major', 'technical'];
  static const _regions = [
    'NCR',
    'CAR',
    'Region I',
    'Region II',
    'Region III',
    'Region IV-A',
    'MIMAROPA',
    'Region V',
    'Region VI',
    'NIR',
    'Region VII',
    'Region VIII',
    'Region IX',
    'Region X',
    'Region XI',
    'Region XII',
    'Region XIII',
    'BARMM',
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) =>
          current.handedOff && !previous.handedOff,
      listener: (context, state) {
        Navigator.of(context).pushReplacementNamed(AppRouter.auth);
      },
      child: BlocBuilder<OnboardingCubit, OnboardingState>(
        builder: (context, state) {
          if (state.loading) {
            return const Scaffold(body: SizedBox.shrink());
          }
          final cubit = context.read<OnboardingCubit>();
          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.appTitle),
              actions: [
                TextButton(
                  onPressed: cubit.skip,
                  child: Text(l10n.skip),
                ),
              ],
            ),
            body: Column(
              children: [
                if (state.failure != null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(state.failure!.message),
                  ),
                Expanded(child: _stepBody(context, state, l10n)),
                _navBar(cubit, state, l10n),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _stepBody(
    BuildContext context,
    OnboardingState state,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<OnboardingCubit>();
    switch (state.draft.currentStep) {
      case 2:
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in _categories)
                  FilterChip(
                    label: Text(_categoryLabel(l10n, category)),
                    selected: state.draft.categories.contains(category),
                    onSelected: (_) => cubit.toggleCategory(category),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final difficulty in _difficulties)
                  FilterChip(
                    label: Text(_difficultyLabel(l10n, difficulty)),
                    selected: state.draft.difficulties.contains(difficulty),
                    onSelected: (_) => cubit.toggleDifficulty(difficulty),
                  ),
              ],
            ),
          ],
        );
      case 3:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final region in _regions)
                ListTile(
                  title: Text(_regionLabel(l10n, region)),
                  selected: state.draft.homeRegion == region,
                  onTap: () => cubit.setHomeRegion(region),
                ),
              TextButton(
                onPressed: cubit.skipRegion,
                child: Text(l10n.skipRegion),
              ),
            ],
          ),
        );
      default:
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.discover),
            Text(l10n.organize),
            Text(l10n.conquer),
            Text(l10n.compare),
          ],
        );
    }
  }

  Widget _navBar(
    OnboardingCubit cubit,
    OnboardingState state,
    AppLocalizations l10n,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (state.draft.currentStep > 1)
            TextButton(
              onPressed: cubit.back,
              child: Text(l10n.back),
            ),
          const Spacer(),
          FilledButton(
            onPressed: cubit.next,
            child: Text(l10n.continueLabel),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(AppLocalizations l10n, String category) {
    return switch (category) {
      'peak' => l10n.peak,
      'trail' => l10n.trail,
      'camp' => l10n.camp,
      'viewpoint' => l10n.viewpoint,
      'waterfall' => l10n.waterfall,
      _ => l10n.landmark,
    };
  }

  String _difficultyLabel(AppLocalizations l10n, String difficulty) {
    return switch (difficulty) {
      'minor' => l10n.minor,
      'major' => l10n.major,
      _ => l10n.technical,
    };
  }

  String _regionLabel(AppLocalizations l10n, String region) {
    return switch (region) {
      'NCR' => l10n.ncr,
      'CAR' => l10n.car,
      'Region I' => l10n.regionI,
      'Region II' => l10n.regionII,
      'Region III' => l10n.regionIII,
      'Region IV-A' => l10n.regionIVA,
      'MIMAROPA' => l10n.mimaropa,
      'Region V' => l10n.regionV,
      'Region VI' => l10n.regionVI,
      'NIR' => l10n.nir,
      'Region VII' => l10n.regionVII,
      'Region VIII' => l10n.regionVIII,
      'Region IX' => l10n.regionIX,
      'Region X' => l10n.regionX,
      'Region XI' => l10n.regionXI,
      'Region XII' => l10n.regionXII,
      'Region XIII' => l10n.regionXIII,
      _ => l10n.barmm,
    };
  }
}
