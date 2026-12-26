import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:tarag/features/onboarding/presentation/widgets/climb_chip.dart';
import 'package:tarag/features/onboarding/presentation/widgets/climb_waypoints.dart';
import 'package:tarag/features/onboarding/presentation/widgets/onboarding_scene.dart';
import 'package:tarag/features/onboarding/presentation/widgets/onboarding_step_indicator.dart';
import 'package:tarag/features/onboarding/presentation/widgets/reveal.dart';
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

  static const _groundHeight = 112.0;

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) =>
          current.handedOff && !previous.handedOff,
      listener: (context, state) {
        Navigator.of(context).pushReplacementNamed(AppRouter.auth);
      },
      child: BlocBuilder<OnboardingCubit, OnboardingState>(
        builder: (context, state) => Scaffold(
          body: state.loading ? null : _climb(context, state),
        ),
      ),
    );
  }

  Widget _climb(BuildContext context, OnboardingState state) {
    final l10n = AppLocalizations.of(context);
    final step = state.draft.currentStep;
    return Stack(
      fit: StackFit.expand,
      children: [
        OnboardingScene(
          step: step,
          groundHeight: _groundHeight + MediaQuery.paddingOf(context).bottom,
        ),
        SafeArea(
          child: Column(
            children: [
              _topBar(context, step, l10n),
              if (state.failure != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(state.failure!.message),
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: Duration(
                    milliseconds:
                        MediaQuery.disableAnimationsOf(context) ? 120 : 320,
                  ),
                  child: SizedBox.expand(
                    key: ValueKey<int>(step),
                    child: _stepBody(context, state, l10n),
                  ),
                ),
              ),
              _continueButton(context, l10n),
            ],
          ),
        ),
      ],
    );
  }

  Widget _topBar(BuildContext context, int step, AppLocalizations l10n) {
    final cubit = context.read<OnboardingCubit>();
    final color = TaragColors.of(context).text;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: step > 1
                  ? IconButton(
                      onPressed: cubit.back,
                      tooltip: l10n.back,
                      color: color,
                      icon: const Icon(Icons.arrow_back_rounded),
                    )
                  : const SizedBox(height: 48),
            ),
          ),
          OnboardingStepIndicator(step: step),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: cubit.skip,
                style: TextButton.styleFrom(
                  foregroundColor: color,
                  minimumSize: const Size(48, 48),
                ),
                child: Text(l10n.skip),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _continueButton(BuildContext context, AppLocalizations l10n) {
    final colors = TaragColors.of(context);
    return SizedBox(
      height: _groundHeight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
        child: FilledButton(
          onPressed: context.read<OnboardingCubit>().next,
          style: FilledButton.styleFrom(
            backgroundColor: colors.onGround,
            foregroundColor: colors.ground,
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            l10n.continueLabel,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _stepBody(
    BuildContext context,
    OnboardingState state,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<OnboardingCubit>();
    final draft = state.draft;
    return switch (draft.currentStep) {
      2 => _question(context, l10n.climbQuestion, [
          [
            for (final category in _categories)
              ClimbChip(
                label: _categoryLabel(l10n, category),
                selected: draft.categories.contains(category),
                onTap: () => cubit.toggleCategory(category),
              ),
          ],
          [
            for (final (i, difficulty) in _difficulties.indexed)
              ClimbChip(
                label: _difficultyLabel(l10n, difficulty),
                peaks: i + 1,
                selected: draft.difficulties.contains(difficulty),
                onTap: () => cubit.toggleDifficulty(difficulty),
              ),
          ],
        ]),
      3 => _question(context, l10n.homeQuestion, [
          [
            for (final region in _regions)
              ClimbChip(
                label: _regionLabel(l10n, region),
                selected: draft.homeRegion == region,
                onTap: () => cubit.setHomeRegion(
                  draft.homeRegion == region ? null : region,
                ),
              ),
          ],
        ]),
      _ => ClimbWaypoints(
          labels: [l10n.discover, l10n.organize, l10n.conquer, l10n.compare],
        ),
    };
  }

  Widget _question(
    BuildContext context,
    String title,
    List<List<Widget>> groups,
  ) {
    var index = 0;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            index: index++,
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 32,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.5,
                  color: TaragColors.of(context).text,
                ),
              ),
            ),
          ),
          for (final chips in groups)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final chip in chips) Reveal(index: index++, child: chip),
                ],
              ),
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
