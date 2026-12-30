import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';
import 'package:tarag/features/track_records/presentation/cubit/track_records_cubit.dart';
import 'package:tarag/features/track_records/presentation/widgets/check_in_status_chip.dart';
import 'package:tarag/l10n/app_localizations.dart';

class TrackRecordsPage extends StatelessWidget {
  const TrackRecordsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TrackRecordsCubit>()..load(),
      child: const _TrackRecordsView(),
    );
  }
}

class _TrackRecordsView extends StatelessWidget {
  const _TrackRecordsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = TaragColors.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: Text(l10n.trackRecords),
        actions: [
          IconButton(
            tooltip: l10n.trailTwin,
            icon: const Icon(Icons.auto_awesome_outlined),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRouter.trailTwin),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<TrackRecordsCubit, TrackRecordsState>(
        builder: (context, state) {
          if (state.loading && state.records.isEmpty) {
            return Center(
              child: CircularProgressIndicator(color: colors.inkMuted),
            );
          }
          if (state.failure != null && state.records.isEmpty) {
            return Center(
              child: Text(
                _failureText(state.failure!, l10n),
                style: TextStyle(color: colors.inkMuted),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<TrackRecordsCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (state.stats != null) ...[
                  _StatsCard(stats: state.stats!),
                  const SizedBox(height: 20),
                ],
                if (state.failure != null) ...[
                  Text(
                    _failureText(state.failure!, l10n),
                    style: TextStyle(color: colors.inkMuted),
                  ),
                  const SizedBox(height: 12),
                ],
                if (state.empty)
                  _EmptyPath(l10n: l10n, colors: colors)
                else
                  for (var i = 0; i < state.records.length; i++)
                    _SummitPathRow(
                      record: state.records[i],
                      isFirst: i == 0,
                      isLast: i == state.records.length - 1,
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});

  final TrackRecordStats stats;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.hairline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _StatTile(
                label: l10n.thisMonth,
                value: stats.currentMonthPoints,
                showAccentDot: true,
              ),
            ),
            Container(width: 1, height: 40, color: colors.hairline),
            const SizedBox(width: 16),
            Expanded(
              child: _StatTile(
                label: l10n.totalPoints,
                value: stats.totalPoints,
                showAccentDot: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.showAccentDot,
  });

  final String label;
  final int value;
  final bool showAccentDot;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return Semantics(
      label: '$label $value',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showAccentDot) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: colors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  style: catalogMono(colors),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: colors.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummitPathRow extends StatelessWidget {
  const _SummitPathRow({
    required this.record,
    required this.isFirst,
    required this.isLast,
  });

  final TrackRecord record;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final name = record.destinationName;
    final title = (name == null || name.isEmpty)
        ? (record.method == 'manual' ? l10n.manualVisit : l10n.gpsCheckIn)
        : name;
    final date = record.loggedAt.toUtc().toIso8601String().substring(0, 10);
    final reason = trackRecordReason(record);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                SizedBox(
                  height: 22,
                  child: isFirst
                      ? null
                      : Center(
                          child: Container(width: 1.5, color: colors.contour),
                        ),
                ),
                _PathNode(record: record),
                Expanded(
                  child: isLast
                      ? const SizedBox.shrink()
                      : Center(
                          child: Container(width: 1.5, color: colors.contour),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.hairline, width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                              title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            CheckInStatusChip(record: record),
                            if (reason != null && reason.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                reason,
                                style: TextStyle(color: colors.inkMuted),
                              ),
                            ],
                            const SizedBox(height: 6),
                            Text(date, style: catalogMono(colors)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PathNode extends StatelessWidget {
  const _PathNode({required this.record});

  final TrackRecord record;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    if (record.isPending) {
      return Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: colors.bg,
          shape: BoxShape.circle,
          border: Border.all(color: colors.statusPending, width: 2),
        ),
      );
    }
    if (record.verificationStatus == 'verified' && record.awardedPoints > 0) {
      return Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(color: colors.ink, shape: BoxShape.circle),
        child: Center(
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: colors.accent,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }
    if (record.verificationStatus == 'not_required' ||
        record.method == 'manual') {
      return Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: colors.bg,
          shape: BoxShape.circle,
          border: Border.all(color: colors.ink, width: 1.5),
        ),
      );
    }
    final fill = switch (record.verificationStatus) {
      'needs_review' => colors.statusReview,
      'rejected' => colors.statusError,
      _ => colors.statusNeutral,
    };
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
    );
  }
}

class _EmptyPath extends StatelessWidget {
  const _EmptyPath({required this.l10n, required this.colors});

  final AppLocalizations l10n;
  final TaragColors colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const TaragImagePlaceholder(
            width: 88,
            height: 88,
            borderRadius: BorderRadius.all(Radius.circular(16)),
            iconSize: 32,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.yourClimbsEmpty,
            style: TextStyle(color: colors.inkMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

String _failureText(Failure failure, AppLocalizations l10n) {
  if (failure.code == 'offline') return l10n.offline;
  if (failure.code == 'timeout') return l10n.requestTimedOut;
  return failure.message;
}
