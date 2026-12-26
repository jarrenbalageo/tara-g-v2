import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';
import 'package:tarag/features/onboarding/presentation/rive/onboarding_ridgeline_inputs.dart';
import 'package:tarag/features/onboarding/presentation/widgets/onboarding_ridge_fallback.dart';

class OnboardingRidgeline extends StatefulWidget {
  const OnboardingRidgeline({
    super.key,
    required this.step,
    this.assetPath = 'assets/rive/onboarding_ridgeline.riv',
  });

  final int step;
  final String assetPath;

  @override
  State<OnboardingRidgeline> createState() => _OnboardingRidgelineState();
}

class _OnboardingRidgelineState extends State<OnboardingRidgeline> {
  FileLoader? _fileLoader;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    _openLoader();
  }

  @override
  void didUpdateWidget(OnboardingRidgeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _fileLoader?.dispose();
      _failed = false;
      _openLoader();
    }
  }

  void _openLoader() {
    try {
      final loader = FileLoader.fromAsset(
        widget.assetPath,
        riveFactory: Factory.rive,
      );
      _fileLoader = loader;
      _preload(loader);
    } catch (_) {
      _fileLoader = null;
      _failed = true;
    }
  }

  Future<void> _preload(FileLoader loader) async {
    try {
      await loader.file();
    } catch (_) {
      if (!mounted || !identical(_fileLoader, loader)) return;
      setState(() => _failed = true);
    }
  }

  void _writeInputs(RiveLoaded loaded, OnboardingRidgelineInputs inputs) {
    try {
      final viewModel = loaded.controller.viewModelInstance;
      viewModel?.number('step')?.value = inputs.step;
      viewModel?.boolean('isDark')?.value = inputs.isDark;
      viewModel?.boolean('reducedMotion')?.value = inputs.reducedMotion;
    } catch (_) {
      // Presentation-only; a bad bind must not block onboarding.
    }
  }

  @override
  void dispose() {
    _fileLoader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inputs = OnboardingRidgelineInputs.from(
      currentStep: widget.step,
      brightness: Theme.of(context).brightness,
      disableAnimations: MediaQuery.disableAnimationsOf(context),
    );
    final loader = _fileLoader;
    if (_failed || loader == null) {
      return const SizedBox(
        height: 220,
        width: double.infinity,
        child: OnboardingRidgeFallback(),
      );
    }

    return SizedBox(
      height: 220,
      width: double.infinity,
      child: RiveWidgetBuilder(
        fileLoader: loader,
        artboardSelector: ArtboardSelector.byName('OnboardingRidgeline'),
        stateMachineSelector: StateMachineSelector.byName(
          'OnboardingRidgelineSM',
        ),
        // rive 0.15 binds DataBind.auto() at controller construction.
        controller: (file) => RiveWidgetController(
          file,
          artboardSelector: ArtboardSelector.byName('OnboardingRidgeline'),
          stateMachineSelector: StateMachineSelector.byName(
            'OnboardingRidgelineSM',
          ),
          main: DataBind.auto(),
        ),
        builder: (context, state) => switch (state) {
          RiveLoading() => const OnboardingRidgeFallback(),
          RiveFailed() => const OnboardingRidgeFallback(),
          RiveLoaded() => _RiveRidge(
            loaded: state,
            inputs: inputs,
            writeInputs: _writeInputs,
          ),
        },
      ),
    );
  }
}

class _RiveRidge extends StatelessWidget {
  const _RiveRidge({
    required this.loaded,
    required this.inputs,
    required this.writeInputs,
  });

  final RiveLoaded loaded;
  final OnboardingRidgelineInputs inputs;
  final void Function(RiveLoaded loaded, OnboardingRidgelineInputs inputs)
  writeInputs;

  @override
  Widget build(BuildContext context) {
    writeInputs(loaded, inputs);
    return RiveWidget(controller: loaded.controller);
  }
}
