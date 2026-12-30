import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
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
                      height: 260,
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
                      onPressed: state.busy || !overview.privacy.publicRecaps
                          ? null
                          : () => _share(overview),
                      child: Text(l10n.shareRecap),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _PrivacySection(
                    privacy: overview.privacy,
                    busy: state.busy,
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
    return Row(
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
          '${l10n.quarterlyRecap} · ${overview.period}'.toUpperCase(),
          style: catalogMono(colors),
        ),
        if (overview.fromCache) ...[
          const Spacer(),
          Text(l10n.saved.toUpperCase(), style: catalogMono(colors)),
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
      'opted_out' => l10n.trailTwinOptedOut,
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
    return _RecapSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l10n.verifiedSummits.toUpperCase(), style: catalogMono(colors)),
          Text(
            '${recap.verifiedCount}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Row(
            children: [
              Expanded(
                child: _StatPair(
                  label: l10n.elevationLabel,
                  value: '${recap.totalElevationM} m',
                ),
              ),
              Expanded(
                child: _StatPair(
                  label: l10n.activityDays,
                  value: '${recap.activityDays}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.recap});

  final QuarterlyRecapData recap;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return _RecapSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l10n.difficulty.toUpperCase(), style: catalogMono(colors)),
          Row(
            children: [
              Expanded(
                child: _StatPair(
                  label: catalogDifficultyLabel(l10n, 'minor'),
                  value: '${recap.minorCount}',
                ),
              ),
              Expanded(
                child: _StatPair(
                  label: catalogDifficultyLabel(l10n, 'major'),
                  value: '${recap.majorCount}',
                ),
              ),
              Expanded(
                child: _StatPair(
                  label: catalogDifficultyLabel(l10n, 'technical'),
                  value: '${recap.technicalCount}',
                ),
              ),
            ],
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
    final match = overview.match ?? overview.recap?.twin;
    return _RecapSurface(
      child: match == null
          ? Center(
              child: Text(
                overview.twinStatus == 'opted_out'
                    ? l10n.trailTwinOptedOut
                    : l10n.trailTwinUnmatched,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.trailTwin.toUpperCase(), style: catalogMono(colors)),
                Row(
                  children: [
                    TripAvatar(
                      name: match.displayName,
                      url: match.avatarUrl,
                      size: 48,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            match.displayName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${(match.matchScore * 100).round()}%',
                            style: catalogMono(colors),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (match.sharedRegions.isNotEmpty)
                  Text(
                    match.sharedRegions.join(' · ').toUpperCase(),
                    style: catalogMono(colors),
                  ),
              ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.hairline),
        ),
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      ),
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
