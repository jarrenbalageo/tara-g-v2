import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/presentation/bloc/destination_detail_bloc.dart';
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
          appBar: AppBar(
            title: Text(destination?.name ?? l10n.catalogTitle),
          ),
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
    if (state.failure?.code == 'not_found' ||
        (state.empty && destination == null)) {
      return Center(child: Text(l10n.destinationNotFound));
    }
    if (state.loading && destination == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.failure != null && destination == null) {
      return Center(child: Text(_failureText(state.failure!, l10n)));
    }
    if (destination == null) {
      return Center(child: Text(l10n.destinationNotFound));
    }
    final trail = destination.trail;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.failure != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(_failureText(state.failure!, l10n)),
          )
        else if (state.fromCache && !state.loading)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              l10n.offline,
              style: TextStyle(color: colors.inkMuted),
            ),
          ),
        Text(destination.name, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        _field(l10n.category, _categoryLabel(l10n, destination.category)),
        _field(l10n.difficulty, _difficultyLabel(l10n, destination.difficulty)),
        _field(
          l10n.accessStatus,
          _status(l10n, destination.accessStatus),
        ),
        _field(
          l10n.lastChecked,
          _text(l10n, destination.accessStatusCheckedAt),
        ),
        _field(l10n.registration, _registration(l10n, trail)),
        _field(l10n.guide, _guide(l10n, trail)),
        _field(l10n.fees, _text(l10n, trail?.feesText)),
        _value(destination.region),
        _value(
          destination.elevationM == null
              ? l10n.unknownValue
              : '${destination.elevationM}',
        ),
      ],
    );
  }

  Widget _field(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          Text(value),
        ],
      ),
    );
  }

  Widget _value(String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(value),
    );
  }
}

String _text(AppLocalizations l10n, String? value) {
  if (value == null || value.isEmpty) return l10n.unknownValue;
  return value;
}

String _status(AppLocalizations l10n, String? value) {
  if (value == null || value.isEmpty || value == 'unknown') {
    return l10n.unknownValue;
  }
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

String _categoryLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'peak' => l10n.peak,
    'trail' => l10n.trail,
    'camp' => l10n.camp,
    'viewpoint' => l10n.viewpoint,
    'waterfall' => l10n.waterfall,
    'landmark' => l10n.landmark,
    _ => value.isEmpty ? l10n.unknownValue : value,
  };
}

String _difficultyLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'minor' => l10n.minor,
    'major' => l10n.major,
    'technical' => l10n.technical,
    _ => value.isEmpty ? l10n.unknownValue : value,
  };
}
