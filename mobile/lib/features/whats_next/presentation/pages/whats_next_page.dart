import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_filter_chips.dart';
import 'package:tarag/features/catalog/presentation/widgets/difficulty_chip.dart';
import 'package:tarag/features/catalog/presentation/widgets/status_chip.dart';
import 'package:tarag/features/whats_next/domain/entities/whats_next.dart';
import 'package:tarag/features/whats_next/domain/usecases/whats_next_usecases.dart';
import 'package:tarag/l10n/app_localizations.dart';

enum WhatsNextStatus { initial, picking, result, empty, error }

class WhatsNextState {
  const WhatsNextState({
    this.status = WhatsNextStatus.initial,
    this.filter = const WhatsNextFilter(),
    this.destination,
    this.relax = const [],
    this.failure,
    this.planned = const [],
  });

  final WhatsNextStatus status;
  final WhatsNextFilter filter;
  final Destination? destination;
  final List<String> relax;
  final Failure? failure;
  final List<Destination> planned;

  bool get busy => status == WhatsNextStatus.picking;
  bool get saved => planned.any((d) => d.id == destination?.id);

  WhatsNextState copyWith({
    WhatsNextStatus? status,
    WhatsNextFilter? filter,
    Destination? destination,
    List<String>? relax,
    Failure? failure,
    List<Destination>? planned,
  }) {
    return WhatsNextState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      destination: destination ?? this.destination,
      relax: relax ?? this.relax,
      failure: failure ?? this.failure,
      planned: planned ?? this.planned,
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

  bool _saving = false;

  /// Shows cached data first, then refreshes planned climbs from the server.
  Future<void> load() async {
    try {
      final last = await _fetchDestination.last();
      final cached = await _listSaved.cached();
      if (isClosed) return;
      final showLast = last != null && state.status == WhatsNextStatus.initial;
      emit(
        state.copyWith(
          status: showLast ? WhatsNextStatus.result : null,
          destination: showLast ? last : null,
          planned: cached,
        ),
      );
      final planned = await _listSaved();
      if (isClosed || _saving) return;
      emit(state.copyWith(planned: planned));
    } catch (error) {
      debugPrint('WhatsNextCubit.load: $error');
    }
  }

  void setFilter(WhatsNextFilter filter) {
    if (isClosed) return;
    emit(state.copyWith(filter: filter));
  }

  Future<void> relax(String constraint) {
    setFilter(switch (constraint) {
      'difficulties' => state.filter.copyWith(difficulties: const []),
      _ => state.filter.copyWith(categories: const []),
    });
    return pick();
  }

  Future<void> pick() async {
    if (state.busy) return;
    emit(state.copyWith(status: WhatsNextStatus.picking));
    try {
      final result = await _pick(state.filter);
      if (isClosed) return;
      if (result.destinationId == null) {
        emit(
          state.copyWith(status: WhatsNextStatus.empty, relax: result.relax),
        );
        return;
      }
      final destination = await _fetchDestination(result.destinationId!);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: WhatsNextStatus.result,
          destination: destination,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(status: WhatsNextStatus.error, failure: failure));
    }
  }

  Future<void> toggleSave() async {
    final destination = state.destination;
    if (destination == null || state.busy || _saving) return;
    _saving = true;
    final before = state.planned;
    final wasSaved = state.saved;
    emit(
      state.copyWith(
        status: WhatsNextStatus.result,
        planned: wasSaved
            ? [
                for (final d in before)
                  if (d.id != destination.id) d,
              ]
            : [destination, ...before],
      ),
    );
    try {
      await (wasSaved ? _unsave(destination.id) : _save(destination.id));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          planned: before,
          status: WhatsNextStatus.error,
          failure: failure,
        ),
      );
    } finally {
      _saving = false;
    }
  }
}

class WhatsNextPage extends StatelessWidget {
  const WhatsNextPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WhatsNextCubit>()..load(),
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
    final fade = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 120 : 200,
    );
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.whatsNext)),
      body: BlocBuilder<WhatsNextCubit, WhatsNextState>(
        builder: (context, state) {
          final cubit = context.read<WhatsNextCubit>();
          final destination = state.destination;
          final empty = state.status == WhatsNextStatus.empty;
          final showCard = destination != null && !state.busy && !empty;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              _Filters(filter: state.filter, onChanged: cubit.setFilter),
              const SizedBox(height: 16),
              if (state.status == WhatsNextStatus.error &&
                  state.failure != null) ...[
                _ErrorRow(message: _failureText(state.failure!, l10n)),
                const SizedBox(height: 16),
              ],
              AnimatedSwitcher(
                duration: fade,
                child: state.busy
                    ? const _CompassLoader()
                    : empty
                    ? _EmptyResult(relax: state.relax, onRelax: cubit.relax)
                    : destination == null
                    ? const SizedBox.shrink()
                    : _NextClimbCard(
                        key: ValueKey(destination.id),
                        destination: destination,
                        saved: state.saved,
                        onSave: cubit.toggleSave,
                        onShuffle: cubit.pick,
                      ),
              ),
              // Shuffle on the card already picks again.
              if (!showCard)
                FilledButton(
                  onPressed: state.busy ? null : cubit.pick,
                  child: Text(l10n.pickForMe),
                ),
              if (state.planned.isNotEmpty) ...[
                const SizedBox(height: 32),
                Text(
                  l10n.plannedClimbs.toUpperCase(),
                  semanticsLabel: l10n.plannedClimbs,
                  style: catalogMono(colors),
                ),
                for (final climb in state.planned) ...[
                  const SizedBox(height: 12),
                  _PlannedRow(destination: climb),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.filter, required this.onChanged});

  final WhatsNextFilter filter;
  final ValueChanged<WhatsNextFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ChipRow(
          label: l10n.difficulty,
          children: [
            for (final value in const ['minor', 'major', 'technical'])
              CatalogFilterChip(
                label: catalogDifficultyLabel(l10n, value),
                selected: filter.difficulties.contains(value),
                onTap: () => onChanged(
                  filter.copyWith(
                    difficulties: _toggled(filter.difficulties, value),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _ChipRow(
          label: l10n.category,
          children: [
            for (final value in const [
              'peak',
              'trail',
              'camp',
              'viewpoint',
              'waterfall',
              'landmark',
            ])
              CatalogFilterChip(
                icon: catalogCategoryIcon(value),
                label: catalogCategoryLabel(l10n, value),
                selected: filter.categories.contains(value),
                onTap: () => onChanged(
                  filter.copyWith(
                    categories: _toggled(filter.categories, value),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  List<String> _toggled(List<String> values, String value) =>
      values.contains(value)
      ? [
          for (final v in values)
            if (v != value) v,
        ]
      : [...values, value];
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(spacing: 8, children: children),
      ),
    );
  }
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 18, color: colors.statusError),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(color: colors.statusError)),
          ),
        ],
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
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: RotationTransition(
          turns: _controller,
          child: Icon(
            Icons.explore_outlined,
            size: 48,
            color: TaragColors.of(context).inkMuted,
          ),
        ),
      ),
    );
  }
}

class _NextClimbCard extends StatelessWidget {
  const _NextClimbCard({
    super.key,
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
    final radius = BorderRadius.circular(24);
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.hairline, width: 1),
      ),
      child: InkWell(
        onTap: () => _openDestination(context, destination.id),
        borderRadius: radius,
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
                  Expanded(
                    child: Text(
                      l10n.yourNextClimb.toUpperCase(),
                      semanticsLabel: l10n.yourNextClimb,
                      style: catalogMono(colors, color: colors.accentInk),
                    ),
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
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Text(
                  destination.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DifficultyChip(difficulty: destination.difficulty),
                  StatusChip(status: destination.accessStatus),
                  if (destination.accessStatusCheckedAt != null)
                    Text(
                      catalogDateLabel(l10n, destination.accessStatusCheckedAt),
                      semanticsLabel:
                          '${l10n.lastChecked} ${catalogDateLabel(l10n, destination.accessStatusCheckedAt)}',
                      style: catalogMono(colors),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onSave,
                      icon: Icon(
                        saved ? Icons.bookmark : Icons.bookmark_outline,
                        size: 20,
                      ),
                      label: Text(saved ? l10n.saved : l10n.save),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    onPressed: onShuffle,
                    tooltip: l10n.shuffle,
                    icon: const Icon(Icons.shuffle, size: 20),
                    style: IconButton.styleFrom(
                      foregroundColor: colors.ink,
                      side: BorderSide(color: colors.border),
                      minimumSize: const Size.square(48),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRouter.tripRoomNew,
                    arguments: {
                      'destinationId': destination.id,
                      'destinationName': destination.name,
                    },
                  ),
                  icon: const Icon(Icons.group_add_outlined, size: 18),
                  label: Text(l10n.planTrip),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({required this.relax, required this.onRelax});

  final List<String> relax;
  final ValueChanged<String> onRelax;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final removable = {
      if (relax.contains('difficulties')) 'difficulties': l10n.difficulty,
      if (relax.contains('categories')) 'categories': l10n.category,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              removable.isEmpty ? l10n.noClimbsMatch : l10n.noMatchHint,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final MapEntry(:key, :value) in removable.entries) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => onRelax(key),
              icon: const Icon(Icons.close, size: 18),
              label: Text(value),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlannedRow extends StatelessWidget {
  const _PlannedRow({required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final radius = BorderRadius.circular(16);
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.hairline, width: 1),
      ),
      child: InkWell(
        onTap: () => _openDestination(context, destination.id),
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const TaragNetworkImage(
                imageUrl: null,
                width: 48,
                height: 48,
                borderRadius: BorderRadius.all(Radius.circular(12)),
                placeholderIconSize: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        DifficultyChip(difficulty: destination.difficulty),
                        StatusChip(status: destination.accessStatus),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _openDestination(BuildContext context, String id) =>
    Navigator.of(context).pushNamed(AppRouter.destination(id));

String _failureText(Failure failure, AppLocalizations l10n) {
  if (failure.code == 'offline') return l10n.offline;
  if (failure.code == 'timeout') return l10n.requestTimedOut;
  return failure.message;
}
