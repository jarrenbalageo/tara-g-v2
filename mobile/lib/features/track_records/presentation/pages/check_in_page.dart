import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/track_records/presentation/bloc/check_in_bloc.dart';
import 'package:tarag/features/track_records/presentation/widgets/check_in_status_chip.dart';
import 'package:tarag/features/track_records/presentation/widgets/summit_reward_modal.dart';
import 'package:tarag/l10n/app_localizations.dart';

class CheckInPage extends StatelessWidget {
  const CheckInPage({super.key, required this.destinationId});

  final String destinationId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CheckInBloc>(),
      child: _CheckInView(destinationId: destinationId),
    );
  }
}

class _CheckInView extends StatelessWidget {
  const _CheckInView({required this.destinationId});

  final String destinationId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = TaragColors.of(context);
    return BlocListener<CheckInBloc, CheckInState>(
      listenWhen: (previous, current) =>
          previous.record != current.record &&
          current.status == CheckInStatus.verified &&
          (current.record?.awardedPoints ?? 0) > 0,
      listener: (context, state) {
        final record = state.record;
        if (record != null) {
          SummitRewardModal.show(context, record);
        }
      },
      child: Scaffold(
        backgroundColor: colors.bg,
        appBar: AppBar(title: Text(l10n.logClimb)),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BlocBuilder<CheckInBloc, CheckInState>(
                builder: (context, state) {
                  return FilledButton(
                    onPressed: state.busy
                        ? null
                        : () => context.read<CheckInBloc>().add(
                            CheckInGpsRequested(destinationId),
                          ),
                    child: Text(l10n.captureGps),
                  );
                },
              ),
              const SizedBox(height: 12),
              BlocBuilder<CheckInBloc, CheckInState>(
                builder: (context, state) {
                  return OutlinedButton(
                    onPressed: state.busy
                        ? null
                        : () => context.read<CheckInBloc>().add(
                            CheckInManualRequested(destinationId),
                          ),
                    child: Text(l10n.manualVisit),
                  );
                },
              ),
              const SizedBox(height: 20),
              BlocBuilder<CheckInBloc, CheckInState>(
                builder: (context, state) {
                  if (state.status == CheckInStatus.initial) {
                    return const SizedBox.shrink();
                  }
                  if (state.busy) {
                    return Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.inkMuted,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            state.status == CheckInStatus.capturing
                                ? l10n.captureGps
                                : l10n.pendingUpload,
                            style: TextStyle(color: colors.inkMuted),
                          ),
                        ),
                      ],
                    );
                  }
                  final record = state.record;
                  if (record != null) {
                    final reason = trackRecordReason(record);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CheckInStatusChip(record: record),
                        if (reason != null && reason.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(reason, style: TextStyle(color: colors.inkMuted)),
                        ],
                      ],
                    );
                  }
                  final text = state.status == CheckInStatus.permissionDenied
                      ? l10n.permissionDenied
                      : (state.failure?.message ?? l10n.notVerified);
                  return Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 18,
                        color: colors.statusError,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(text, style: TextStyle(color: colors.ink)),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
