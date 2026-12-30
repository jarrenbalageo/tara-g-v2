import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/track_records/presentation/bloc/check_in_bloc.dart';
import 'package:tarag/features/track_records/presentation/track_record_status.dart';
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
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.logClimb)),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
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
            const SizedBox(height: 16),
            BlocBuilder<CheckInBloc, CheckInState>(
              builder: (context, state) {
                if (state.status == CheckInStatus.initial) {
                  return const SizedBox.shrink();
                }
                final label = _label(l10n, state);
                return Row(
                  children: [
                    if (state.busy) ...[
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.inkMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: TextStyle(color: colors.inkMuted),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _label(AppLocalizations l10n, CheckInState state) {
    return switch (state.status) {
      CheckInStatus.initial => '',
      CheckInStatus.capturing => l10n.captureGps,
      CheckInStatus.submitting => l10n.pendingUpload,
      CheckInStatus.pendingUpload => l10n.pendingUpload,
      CheckInStatus.manualSaved => l10n.savedManual,
      CheckInStatus.permissionDenied => l10n.permissionDenied,
      CheckInStatus.error => state.failure?.message ?? l10n.notVerified,
      CheckInStatus.verified ||
      CheckInStatus.needsReview ||
      CheckInStatus.rejected =>
        state.record != null
            ? trackRecordStatusLabel(l10n, state.record!)
            : l10n.verified,
    };
  }
}
