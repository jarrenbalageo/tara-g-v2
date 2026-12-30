import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/community_sites/domain/entities/community_submission.dart';
import 'package:tarag/features/community_sites/presentation/cubit/community_sites_cubit.dart';
import 'package:tarag/features/trip_rooms/presentation/widgets/trip_room_widgets.dart';
import 'package:tarag/l10n/app_localizations.dart';

class CommunitySubmissionsPage extends StatelessWidget {
  const CommunitySubmissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CommunitySitesCubit>()..load(),
      child: const _CommunitySubmissionsView(),
    );
  }
}

class _CommunitySubmissionsView extends StatelessWidget {
  const _CommunitySubmissionsView();

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<CommunitySitesCubit>();

    Future<void> openSubmit() async {
      final created = await Navigator.of(context)
          .pushNamed(AppRouter.communitySiteNew);
      if (created == true && context.mounted) {
        await cubit.load();
      }
    }

    Future<void> withdraw(String id) async {
      final confirmed = await confirmTripAction(
        context,
        title: l10n.withdrawTitle,
        action: l10n.withdrawSubmission,
        dismiss: l10n.keepSubmission,
      );
      if (confirmed) await cubit.withdraw(id);
    }

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: Text(l10n.communitySites),
        actions: [
          IconButton(
            tooltip: l10n.submitSite,
            icon: const Icon(Icons.add),
            onPressed: openSubmit,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<CommunitySitesCubit, CommunitySitesState>(
        builder: (context, state) {
          if (state.loading && state.submissions.isEmpty) {
            return Center(
              child: CircularProgressIndicator(color: colors.inkMuted),
            );
          }
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                if (state.failure != null) ...[
                  TripRoomErrorBanner(failure: state.failure!),
                  const SizedBox(height: 16),
                ],
                if (state.submissions.isEmpty && state.failure == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 48),
                    child: Column(
                      children: [
                        const TaragImagePlaceholder(
                          width: 120,
                          height: 120,
                          borderRadius: BorderRadius.all(Radius.circular(40)),
                          iconSize: 40,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.noSubmissionsYet,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: openSubmit,
                          child: Text(l10n.submitSite),
                        ),
                      ],
                    ),
                  ),
                for (final item in state.submissions) ...[
                  _SubmissionCard(
                    submission: item,
                    busy: state.busy,
                    onWithdraw: () => withdraw(item.id),
                  ),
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

class _SubmissionCard extends StatelessWidget {
  const _SubmissionCard({
    required this.submission,
    required this.busy,
    required this.onWithdraw,
  });

  final CommunitySubmission submission;
  final bool busy;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.hairline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _SubmissionStatusChip(status: submission.status),
                Text(
                  '${catalogCategoryLabel(l10n, submission.category)} · ${submission.region}'
                      .toUpperCase(),
                  style: catalogMono(colors),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(submission.name, style: text.titleMedium),
            if (submission.possibleDuplicateName != null)
              _CardNote(
                icon: Icons.warning_amber_outlined,
                text:
                    '${l10n.possibleDuplicate}: ${submission.possibleDuplicateName}',
                color: colors.statusPending,
              ),
            if (submission.gpxStatus != null)
              switch (submission.gpxStatus) {
                'parsed' => _CardNote(
                  icon: Icons.route,
                  text: submission.gpxDistanceM == null
                      ? 'GPX'
                      : 'GPX · ${(submission.gpxDistanceM! / 1000).toStringAsFixed(1)} km',
                  color: colors.inkMuted,
                ),
                'failed' => _CardNote(
                  icon: Icons.error_outline,
                  text: l10n.gpxFailed,
                  color: colors.statusError,
                ),
                _ => _CardNote(
                  icon: Icons.schedule,
                  text: l10n.gpxProcessing,
                  color: colors.statusPending,
                ),
              },
            if (submission.status == 'pending') ...[
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: busy ? null : onWithdraw,
                child: Text(l10n.withdrawSubmission),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CardNote extends StatelessWidget {
  const _CardNote({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}

class _SubmissionStatusChip extends StatelessWidget {
  const _SubmissionStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final (Color color, IconData icon, String label) = switch (status) {
      'approved' => (
        colors.statusVerified,
        Icons.check_circle_outline,
        l10n.submissionApproved,
      ),
      'in_review' => (
        colors.statusReview,
        Icons.rate_review_outlined,
        l10n.submissionInReview,
      ),
      'rejected' => (
        colors.statusError,
        Icons.cancel_outlined,
        l10n.submissionRejected,
      ),
      'withdrawn' => (
        colors.statusNeutral,
        Icons.undo,
        l10n.submissionWithdrawn,
      ),
      _ => (colors.statusPending, Icons.schedule, l10n.submissionPending),
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.hairline),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                label.toUpperCase(),
                style: catalogMono(colors, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
