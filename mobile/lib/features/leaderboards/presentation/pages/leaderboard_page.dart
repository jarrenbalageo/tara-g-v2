import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/leaderboards/domain/entities/leaderboard.dart';
import 'package:tarag/features/leaderboards/presentation/cubit/leaderboard_cubit.dart';
import 'package:tarag/l10n/app_localizations.dart';

const _psgcRegions = [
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

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LeaderboardCubit>()..load(),
      child: const _LeaderboardView(),
    );
  }
}

class _LeaderboardView extends StatelessWidget {
  const _LeaderboardView();

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: Text(l10n.rankings),
        actions: [
          TextButton(
            onPressed: () => _showScoringSheet(context, l10n, colors),
            child: Text(
              l10n.howScoringWorks,
              style: TextStyle(color: colors.accentInk),
            ),
          ),
        ],
      ),
      body: BlocBuilder<LeaderboardCubit, LeaderboardState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => context.read<LeaderboardCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                _ScopeBar(state: state),
                if (state.scope == 'region') ...[
                  const SizedBox(height: 10),
                  _RegionPicker(selected: state.region),
                ],
                const SizedBox(height: 16),
                if (state.myRank != null) ...[
                  _MyRankCard(myRank: state.myRank!),
                  const SizedBox(height: 16),
                ],
                if (state.fromCache && state.generatedAt != null) ...[
                  Text(
                    '${l10n.lastUpdated} ${state.generatedAt!.toUtc().toIso8601String().substring(0, 10)}',
                    style: catalogMono(colors),
                  ),
                  const SizedBox(height: 10),
                ],
                if (state.loading && state.entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(color: colors.inkMuted),
                    ),
                  )
                else if (state.failure != null && state.entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        _failureText(state.failure!, l10n),
                        style: TextStyle(color: colors.inkMuted),
                      ),
                    ),
                  )
                else if (state.empty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        l10n.noRankingsYet,
                        style: TextStyle(color: colors.inkMuted),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  for (final entry in state.entries) ...[
                    _LeaderboardRow(entry: entry),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _showScoringSheet(
    BuildContext context,
    AppLocalizations l10n,
    TaragColors colors,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.howScoringWorks,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.scoringRulesSummary,
              style: TextStyle(color: colors.inkMuted),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.done),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScopeBar extends StatelessWidget {
  const _ScopeBar({required this.state});

  final LeaderboardState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        _ScopeChip(
          label: l10n.globalScope,
          selected: state.scope == 'global',
          onTap: () => context.read<LeaderboardCubit>().setScope('global'),
        ),
        const SizedBox(width: 8),
        _ScopeChip(
          label: l10n.regionalScope,
          selected: state.scope == 'region',
          onTap: () => context.read<LeaderboardCubit>().setScope('region'),
        ),
      ],
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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

class _RegionPicker extends StatelessWidget {
  const _RegionPicker({required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _psgcRegions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final region = _psgcRegions[index];
          return _ScopeChip(
            label: region,
            selected: region == selected,
            onTap: () => context.read<LeaderboardCubit>().setRegion(region),
          );
        },
      ),
    );
  }
}

class _MyRankCard extends StatelessWidget {
  const _MyRankCard({required this.myRank});

  final MyLeaderboardRank myRank;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final rankLabel = myRank.rank != null ? '#${myRank.rank}' : l10n.unranked;
    final best = myRank.bestPreviousMonthPoints;
    final progress = best > 0
        ? math.min(1.0, myRank.points / best)
        : 0.0;

    return Semantics(
      label: '${myRank.points} points this month',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: colors.ink, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l10n.thisMonthsClimb.toUpperCase(),
                    style: catalogMono(colors),
                  ),
                  const Spacer(),
                  Text(
                    rankLabel.toUpperCase(),
                    style: catalogMono(colors, color: colors.ink),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${myRank.points} PTS',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colors.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.youLabel.toUpperCase(),
                    style: catalogMono(colors),
                  ),
                ],
              ),
              if (best > 0) ...[
                const SizedBox(height: 12),
                _PointsTrack(
                  progress: progress,
                  reduceMotion: reduceMotion,
                  colors: colors,
                ),
                const SizedBox(height: 6),
                Text(
                  '${l10n.vsBestMonth.toUpperCase()}: $best PTS',
                  style: catalogMono(colors),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PointsTrack extends StatelessWidget {
  const _PointsTrack({
    required this.progress,
    required this.reduceMotion,
    required this.colors,
  });

  final double progress;
  final bool reduceMotion;
  final TaragColors colors;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 320),
          curve: const Cubic(0.2, 0, 0, 1),
          builder: (context, value, _) {
            final fillWidth = math.max(8.0, width * value);
            return Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 8,
                  width: width,
                  decoration: BoxDecoration(
                    color: colors.sunken,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Container(
                  height: 8,
                  width: value > 0 ? fillWidth : 0,
                  decoration: BoxDecoration(
                    color: colors.ink,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                if (value > 0)
                  Positioned(
                    left: math.max(0.0, fillWidth - 8),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final isTop3 = entry.rank >= 1 && entry.rank <= 3;
    final rankText = isTop3 ? _ordinal(entry.rank) : '${entry.rank}';
    final initial = entry.displayName.trim().isNotEmpty
        ? entry.displayName.trim()[0].toUpperCase()
        : 'H';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isTop3 ? colors.sunken : colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.hairline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Row(
                children: [
                  if (isTop3) ...[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    rankText,
                    style: catalogMono(colors, color: colors.ink),
                  ),
                ],
              ),
            ),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isTop3 ? colors.surface : colors.sunken,
                shape: BoxShape.circle,
                border: Border.all(color: colors.hairline, width: 1),
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: catalogMono(colors, color: colors.ink),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                entry.displayName,
                style: Theme.of(context).textTheme.bodyLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${entry.points} PTS',
              style: catalogMono(colors, color: colors.ink),
            ),
          ],
        ),
      ),
    );
  }

  String _ordinal(int rank) => switch (rank) {
    1 => '1ST',
    2 => '2ND',
    3 => '3RD',
    _ => '$rank',
  };
}

String _failureText(Failure failure, AppLocalizations l10n) {
  if (failure.code == 'offline') return l10n.offline;
  if (failure.code == 'timeout') return l10n.requestTimedOut;
  return failure.message;
}
