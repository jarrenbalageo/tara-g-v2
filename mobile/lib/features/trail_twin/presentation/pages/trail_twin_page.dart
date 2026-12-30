import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_glass_card.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_header.dart';
import 'package:tarag/features/catalog/presentation/widgets/difficulty_chip.dart';
import 'package:tarag/features/trail_twin/domain/entities/trail_twin.dart';
import 'package:tarag/features/trail_twin/presentation/cubit/trail_twin_cubit.dart';
import 'package:tarag/features/trip_rooms/presentation/cubit/trip_room_cubit.dart';
import 'package:tarag/features/trip_rooms/presentation/widgets/trip_room_widgets.dart';
import 'package:tarag/l10n/app_localizations.dart';

class TrailTwinPage extends StatelessWidget {
  const TrailTwinPage({super.key, this.period = 'latest'});

  final String period;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TrailTwinCubit>()..load(period),
      child: _TrailTwinView(period: period),
    );
  }
}

class _TrailTwinView extends StatefulWidget {
  const _TrailTwinView({required this.period});

  final String period;

  @override
  State<_TrailTwinView> createState() => _TrailTwinViewState();
}

class _TrailTwinViewState extends State<_TrailTwinView> {
  final _pages = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _share(TrailTwinOverview overview) async {
    final l10n = AppLocalizations.of(context);
    final (link, failure) = await context.read<TrailTwinCubit>().share(
      overview.period,
    );
    if (!mounted) return;
    if (link != null) {
      await Clipboard.setData(ClipboardData(text: link.shareUrl));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.recapShareCopied)));
      return;
    }
    if (failure != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tripFailureText(failure, l10n))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TrailTwinCubit>();

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.trailTwin)),
      body: BlocBuilder<TrailTwinCubit, TrailTwinState>(
        builder: (context, state) {
          if (state.loading && state.overview == null) {
            return Center(
              child: CircularProgressIndicator(color: colors.inkMuted),
            );
          }
          final overview = state.overview;
          return RefreshIndicator(
            onRefresh: () => cubit.load(widget.period),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                if (state.failure != null) ...[
                  TripRoomErrorBanner(failure: state.failure!),
                  const SizedBox(height: 16),
                ],
                if (overview != null) ...[
                  _PeriodHeader(overview: overview),
                  const SizedBox(height: 16),
                  if (overview.recap == null)
                    _EmptyRecapCard(status: overview.twinStatus)
                  else ...[
                    SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(16) * 21,
                      child: PageView(
                        controller: _pages,
                        onPageChanged: (i) => setState(() => _pageIndex = i),
                        children: [
                          _SummaryCard(recap: overview.recap!),
                          _BreakdownCard(recap: overview.recap!),
                          _MatchCard(overview: overview),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _PageDots(count: 3, active: _pageIndex),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed:
                          state.busy ||
                              overview.fromCache ||
                              !overview.privacy.publicRecaps
                          ? null
                          : () => _share(overview),
                      child: Text(l10n.shareRecap),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _PrivacySection(
                    privacy: overview.privacy,
                    busy: state.busy || overview.fromCache,
                    onOptInChanged: (v) => cubit.setPrivacy(trailTwinOptIn: v),
                    onPublicChanged: (v) => cubit.setPrivacy(publicRecaps: v),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PeriodHeader extends StatelessWidget {
  const _PeriodHeader({required this.overview});

  final TrailTwinOverview overview;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final [year, quarter] = overview.period.split('-');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CatalogHeader(primary: l10n.quarterMonths(quarter), secondary: year),
        if (overview.fromCache) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.cloud_off_outlined, size: 16, color: colors.inkMuted),
              const SizedBox(width: 8),
              Text(l10n.saved.toUpperCase(), style: catalogMono(colors)),
            ],
          ),
        ],
      ],
    );
  }
}

class _EmptyRecapCard extends StatelessWidget {
  const _EmptyRecapCard({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final message = switch (status) {
      'insufficient_activity' => l10n.trailTwinInsufficient,
      _ => l10n.trailTwinNotReady,
    };
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.hairline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const TaragImagePlaceholder(
              width: 96,
              height: 96,
              borderRadius: BorderRadius.all(Radius.circular(32)),
              iconSize: 32,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.recap});

  final QuarterlyRecapData recap;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final elevation = MaterialLocalizations.of(context)
        .formatDecimal(recap.totalElevationM);
    return Stack(
      children: [
        const Positioned.fill(
          child: TaragImagePlaceholder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            iconSize: 0,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: FittedBox(
                            alignment: Alignment.bottomLeft,
                            child: Text(
                              '${recap.verifiedCount}',
                              style: Theme.of(context).textTheme.displayMedium,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.verifiedSummits.toUpperCase(),
                          style: catalogMono(colors, color: colors.ink),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              CatalogGlassCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _StatPair(
                        label: l10n.summitElevation,
                        value: '$elevation m',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatPair(
                        label: l10n.activityDays,
                        value: '${recap.activityDays}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.recap});

  final QuarterlyRecapData recap;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return _RecapSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (difficulty, count) in [
            ('minor', recap.minorCount),
            ('major', recap.majorCount),
            ('technical', recap.technicalCount),
          ])
            MergeSemantics(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: DifficultyChip(difficulty: difficulty),
                        ),
                      ),
                      Text(
                        '$count',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: recap.verifiedCount == 0
                          ? 0
                          : count / recap.verifiedCount,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(999),
                      color: colors.ink,
                      backgroundColor: colors.sunken,
                    ),
                  ),
                ],
              ),
            ),
          if (recap.preferredRegions.isNotEmpty)
            Text(
              recap.preferredRegions.join(' · ').toUpperCase(),
              style: catalogMono(colors),
            ),
        ],
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.overview});

  final TrailTwinOverview overview;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final match = overview.match;
    return _RecapSurface(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (match == null) ...[
              Icon(Icons.people_outline, size: 48, color: colors.inkMuted),
              const SizedBox(height: 16),
              Text(
                switch (overview.twinStatus) {
                  'opted_out' => l10n.trailTwinOptedOut,
                  'insufficient_activity' => l10n.trailTwinInsufficient,
                  _ => l10n.trailTwinUnmatched,
                },
                textAlign: TextAlign.center,
                style: text.titleMedium,
              ),
            ] else ...[
              TripAvatar(
                name: match.displayName,
                url: match.avatarUrl,
                size: 112,
              ),
              const SizedBox(height: 16),
              Text(
                match.displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: text.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n
                    .twinMatchPercent((match.matchScore * 100).round())
                    .toUpperCase(),
                style: catalogMono(colors, color: colors.ink),
              ),
              if (match.sharedRegions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  match.sharedRegions.join(' · ').toUpperCase(),
                  textAlign: TextAlign.center,
                  style: catalogMono(colors),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _RecapSurface extends StatelessWidget {
  const _RecapSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.hairline),
      ),
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    );
  }
}

class _StatPair extends StatelessWidget {
  const _StatPair({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: catalogMono(colors)),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: i == active ? colors.ink : colors.hairline,
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
  }
}

class _PrivacySection extends StatelessWidget {
  const _PrivacySection({
    required this.privacy,
    required this.busy,
    required this.onOptInChanged,
    required this.onPublicChanged,
  });

  final TrailTwinPrivacy privacy;
  final bool busy;
  final ValueChanged<bool> onOptInChanged;
  final ValueChanged<bool> onPublicChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TripRowGroup(
      children: [
        SwitchListTile(
          title: Text(l10n.trailTwinOptIn),
          value: privacy.trailTwinOptIn,
          onChanged: busy ? null : onOptInChanged,
        ),
        SwitchListTile(
          title: Text(l10n.publicRecaps),
          value: privacy.publicRecaps,
          onChanged: busy ? null : onPublicChanged,
        ),
      ],
    );
  }
}
