import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/catalog/presentation/widgets/difficulty_chip.dart';
import 'package:tarag/features/catalog/presentation/widgets/status_chip.dart';
import 'package:tarag/features/whats_next/domain/entities/whats_next.dart';
import 'package:tarag/features/whats_next/domain/usecases/whats_next_usecases.dart';
import 'package:tarag/l10n/app_localizations.dart';

enum WhatsNextStatus { initial, picking, result, empty, saved, error }

class WhatsNextState {
  const WhatsNextState({
    this.status = WhatsNextStatus.initial,
    this.filter = const WhatsNextFilter(),
    this.destination,
    this.relax = const [],
    this.failure,
    this.saved = false,
  });

  final WhatsNextStatus status;
  final WhatsNextFilter filter;
  final Destination? destination;
  final List<String> relax;
  final Failure? failure;
  final bool saved;

  bool get busy => status == WhatsNextStatus.picking;

  WhatsNextState copyWith({
    WhatsNextStatus? status,
    WhatsNextFilter? filter,
    Destination? destination,
    List<String>? relax,
    Failure? failure,
    bool? saved,
    bool clearFailure = false,
  }) {
    return WhatsNextState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      destination: destination ?? this.destination,
      relax: relax ?? this.relax,
      failure: clearFailure ? null : (failure ?? this.failure),
      saved: saved ?? this.saved,
    );
  }
}

class WhatsNextCubit extends Cubit<WhatsNextState> {
  WhatsNextCubit({
    required this._pick,
    required this._fetchDestination,
    required this._save,
    required this._unsave,
    required this._listSaved,
  }) : super(const WhatsNextState());

  final PickWhatsNext _pick;
  final FetchWhatsNextDestination _fetchDestination;
  final SaveWhatsNextDestination _save;
  final UnsaveWhatsNextDestination _unsave;
  final ListSavedDestinations _listSaved;

  final Set<String> _savedIds = {};
  bool _savedLoaded = false;

  void setFilter(WhatsNextFilter filter) {
    if (isClosed) return;
    emit(state.copyWith(filter: filter));
  }

  Future<void> pick() async {
    emit(state.copyWith(status: WhatsNextStatus.picking, clearFailure: true));
    try {
      final result = await _pick(state.filter);
      if (isClosed) return;
      if (result.destinationId == null) {
        emit(
          state.copyWith(
            status: WhatsNextStatus.empty,
            relax: result.relax,
          ),
        );
        return;
      }
      final destination = await _fetchDestination(result.destinationId!);
      if (isClosed) return;
      await _ensureSavedLoaded();
      emit(
        state.copyWith(
          status: WhatsNextStatus.result,
          destination: destination,
          saved: _savedIds.contains(destination.id),
          relax: const [],
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(status: WhatsNextStatus.error, failure: failure));
    }
  }

  Future<void> toggleSave() async {
    final destination = state.destination;
    if (destination == null || state.busy) return;
    final currentlySaved = state.saved;
    emit(state.copyWith(saved: !currentlySaved));
    try {
      if (currentlySaved) {
        await _unsave(destination.id);
        _savedIds.remove(destination.id);
      } else {
        await _save(destination.id);
        _savedIds.add(destination.id);
      }
      if (isClosed) return;
      emit(state.copyWith(status: WhatsNextStatus.saved));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          saved: currentlySaved,
          status: WhatsNextStatus.error,
          failure: failure,
        ),
      );
    }
  }

  Future<void> _ensureSavedLoaded() async {
    if (_savedLoaded) return;
    _savedLoaded = true;
    try {
      final saved = await _listSaved();
      _savedIds
        ..clear()
        ..addAll(saved.map((d) => d.id));
    } on Failure {
      // Offline cache may still have ids; fall through with empty set.
      try {
        final cached = await _listSaved.cached();
        _savedIds
          ..clear()
          ..addAll(cached.map((d) => d.id));
      } catch (_) {
        // Keep empty set; save state will reflect server on next pick.
      }
    }
  }
}

class WhatsNextPage extends StatelessWidget {
  const WhatsNextPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WhatsNextCubit>(),
      child: const _WhatsNextView(),
    );
  }
}

class _WhatsNextView extends StatelessWidget {
  const _WhatsNextView();

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.whatsNext)),
      body: BlocBuilder<WhatsNextCubit, WhatsNextState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              _FilterBar(state: state),
              const SizedBox(height: 16),
              if (state.busy)
                const _CompassLoader()
              else if (state.status == WhatsNextStatus.empty)
                _EmptyCard(relax: state.relax, l10n: l10n, colors: colors)
              else if (state.destination != null)
                _NextClimbCard(
                  destination: state.destination!,
                  saved: state.saved,
                  onSave: () => context.read<WhatsNextCubit>().toggleSave(),
                  onShuffle: () => context.read<WhatsNextCubit>().pick(),
                )
              else if (state.status == WhatsNextStatus.error &&
                  state.failure != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      _failureText(state.failure!, l10n),
                      style: TextStyle(color: colors.inkMuted),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.state});

  final WhatsNextState state;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<WhatsNextCubit>();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.hairline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.yourNextClimb.toUpperCase(),
              style: catalogMono(colors),
            ),
            const SizedBox(height: 10),
            _FilterRow(
              label: l10n.difficulty,
              values: const ['minor', 'major', 'technical'],
              selected: state.filter.difficulties,
              onToggle: (value) {
                final next = [...state.filter.difficulties];
                next.contains(value) ? next.remove(value) : next.add(value);
                cubit.setFilter(
                  state.filter.copyWith(difficulties: next),
                );
              },
            ),
            const SizedBox(height: 8),
            _FilterRow(
              label: l10n.category,
              values: const ['peak', 'trail', 'camp', 'viewpoint', 'waterfall', 'landmark'],
              selected: state.filter.categories,
              onToggle: (value) {
                final next = [...state.filter.categories];
                next.contains(value) ? next.remove(value) : next.add(value);
                cubit.setFilter(state.filter.copyWith(categories: next));
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: state.busy ? null : () => cubit.pick(),
              child: Text(l10n.pickForMe),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.label,
    required this.values,
    required this.selected,
    required this.onToggle,
  });

  final String label;
  final List<String> values;
  final List<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: catalogMono(colors)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in values)
              _FilterChip(
                label: value,
                selected: selected.contains(value),
                onTap: () => onToggle(value),
              ),
          ],
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return Material(
      color: selected ? colors.pill : colors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? colors.pill : colors.hairline,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? colors.onPill : colors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompassLoader extends StatefulWidget {
  const _CompassLoader();

  @override
  State<_CompassLoader> createState() => _CompassLoaderState();
}

class _CompassLoaderState extends State<_CompassLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Transform.rotate(
              angle: _controller.value * 2 * math.pi,
              child: Icon(Icons.explore_outlined, size: 40, color: colors.inkMuted),
            );
          },
        ),
      ),
    );
  }
}

class _NextClimbCard extends StatelessWidget {
  const _NextClimbCard({
    required this.destination,
    required this.saved,
    required this.onSave,
    required this.onShuffle,
  });

  final Destination destination;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final isUnknown = destination.accessStatus == 'unknown';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.hairline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: colors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.yourNextClimb.toUpperCase(),
                  style: catalogMono(colors, color: colors.accentInk),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const TaragNetworkImage(
              imageUrl: null,
              width: double.infinity,
              height: 180,
              borderRadius: BorderRadius.all(Radius.circular(16)),
              placeholderIconSize: 44,
            ),
            const SizedBox(height: 14),
            Text(
              destination.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                DifficultyChip(difficulty: destination.difficulty),
                StatusChip(status: destination.accessStatus),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: onSave,
                    child: Text(saved ? l10n.saved : l10n.save),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: onShuffle,
                    child: Text(l10n.shuffle),
                  ),
                ),
              ],
            ),
            if (isUnknown) ...[
              const SizedBox(height: 10),
              Text(
                l10n.statusNotRecentlyChecked,
                style: catalogMono(colors),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.relax, required this.l10n, required this.colors});

  final List<String> relax;
  final AppLocalizations l10n;
  final TaragColors colors;

  @override
  Widget build(BuildContext context) {
    final hint = relax.isEmpty
        ? l10n.noMatchHint
        : '${l10n.noMatchHint} ${relax.join(', ')}.';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          hint,
          style: TextStyle(color: colors.inkMuted),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

String _failureText(Failure failure, AppLocalizations l10n) {
  if (failure.code == 'offline') return l10n.offline;
  if (failure.code == 'timeout') return l10n.requestTimedOut;
  return failure.message;
}
