import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/presentation/bloc/destination_detail_bloc.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/catalog/presentation/widgets/destination_blob.dart';
import 'package:tarag/features/catalog/presentation/widgets/difficulty_chip.dart';
import 'package:tarag/features/catalog/presentation/widgets/status_chip.dart';
import 'package:tarag/l10n/app_localizations.dart';

class DestinationDetailPage extends StatelessWidget {
  const DestinationDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<DestinationDetailBloc>()
        ..add(DestinationDetailRequested(id)),
      child: const _DestinationDetailView(),
    );
  }
}

class _DestinationDetailView extends StatelessWidget {
  const _DestinationDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = TaragColors.of(context);
    return BlocBuilder<DestinationDetailBloc, DestinationDetailState>(
      builder: (context, state) {
        final destination = state.destination;
        return Scaffold(
          backgroundColor: colors.bg,
          appBar: AppBar(),
          body: _body(context, state, destination, l10n, colors),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    DestinationDetailState state,
    Destination? destination,
    AppLocalizations l10n,
    TaragColors colors,
  ) {
    final muted = TextStyle(color: colors.inkMuted);
    if (state.failure?.code == 'not_found' ||
        (state.empty && destination == null)) {
      return Center(child: Text(l10n.destinationNotFound, style: muted));
    }
    if (state.loading && destination == null) {
      return Center(child: CircularProgressIndicator(color: colors.inkMuted));
    }
    if (state.failure != null && destination == null) {
      return Center(
        child: Text(_failureText(state.failure!, l10n), style: muted),
      );
    }
    if (destination == null) {
      return Center(child: Text(l10n.destinationNotFound, style: muted));
    }
    final trail = destination.trail;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.failure != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_failureText(state.failure!, l10n), style: muted),
            )
          else if (state.fromCache && !state.loading)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l10n.offline, style: muted),
            ),
          Text(
            destination.name,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          DestinationBlob(
            destinationId: destination.id,
            width: null,
            height: 200,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              DifficultyChip(difficulty: destination.difficulty),
              StatusChip(status: destination.accessStatus),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            catalogDateLabel(l10n, destination.accessStatusCheckedAt),
            style: catalogMono(colors),
          ),
          const SizedBox(height: 16),
          _field(
            colors,
            l10n.category,
            catalogCategoryLabel(l10n, destination.category),
          ),
          _field(colors, l10n.registration, _registration(l10n, trail)),
          _field(colors, l10n.guide, _guide(l10n, trail)),
          _field(colors, l10n.fees, _text(l10n, trail?.feesText)),
          _value(colors, destination.region),
          _value(
            colors,
            destination.elevationM == null
                ? l10n.unknownValue
                : '${destination.elevationM}',
          ),
        ],
      ),
    );
  }

  Widget _field(TaragColors colors, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: catalogMono(colors)),
          Text(value, style: catalogMono(colors, color: colors.ink)),
        ],
      ),
    );
  }

  Widget _value(TaragColors colors, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(value, style: catalogMono(colors, color: colors.ink)),
    );
  }
}

String _text(AppLocalizations l10n, String? value) {
  if (value == null || value.isEmpty) return l10n.unknownValue;
  return value;
}

String _registration(AppLocalizations l10n, DestinationTrail? trail) {
  if (trail == null || trail.registrationRequired == null) {
    return l10n.unknownValue;
  }
  final note = trail.registrationNote;
  if (note != null && note.isNotEmpty) return note;
  return _yesNo(l10n, trail.registrationRequired!);
}

String _guide(AppLocalizations l10n, DestinationTrail? trail) {
  if (trail == null || trail.guideRequired == null) return l10n.unknownValue;
  return _yesNo(l10n, trail.guideRequired!);
}

String _yesNo(AppLocalizations l10n, bool value) {
  return value ? l10n.yesValue : l10n.noValue;
}

String _failureText(Failure failure, AppLocalizations l10n) {
  if (failure.code == 'offline') return l10n.offline;
  if (failure.code == 'timeout') return l10n.requestTimedOut;
  return failure.message;
}
