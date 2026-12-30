import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/track_records/domain/entities/track_record.dart';
import 'package:tarag/features/track_records/presentation/cubit/track_records_cubit.dart';
import 'package:tarag/features/track_records/presentation/track_record_status.dart';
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
      appBar: AppBar(title: Text(l10n.trackRecords)),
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (state.stats != null) ...[
                  Text(
                    '${l10n.totalPoints} ${state.stats!.totalPoints}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.thisMonth} ${state.stats!.currentMonthPoints}',
                    style: TextStyle(color: colors.inkMuted),
                  ),
                  const SizedBox(height: 16),
                ],
                if (state.failure != null) ...[
                  Text(
                    _failureText(state.failure!, l10n),
                    style: TextStyle(color: colors.inkMuted),
                  ),
                  const SizedBox(height: 12),
                ],
                if (state.empty)
                  Text(
                    l10n.noRecords,
                    style: TextStyle(color: colors.inkMuted),
                  )
                else
                  for (final record in state.records) ...[
                    _RecordRow(record: record),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record});

  final TrackRecord record;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final name = record.destinationName;
    final title = (name == null || name.isEmpty)
        ? (record.method == 'manual' ? l10n.manualVisit : l10n.gpsCheckIn)
        : name;
    final date = record.loggedAt.toUtc().toIso8601String().substring(0, 10);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.hairline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              trackRecordStatusLabel(l10n, record),
              style: TextStyle(color: colors.inkMuted),
            ),
            const SizedBox(height: 4),
            Text(date, style: TextStyle(color: colors.inkMuted)),
          ],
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
