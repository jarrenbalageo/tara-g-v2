import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/presentation/bloc/destination_detail_bloc.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_glass_card.dart';
import 'package:tarag/features/catalog/presentation/widgets/difficulty_chip.dart';
import 'package:tarag/features/catalog/presentation/widgets/status_chip.dart';
import 'package:tarag/l10n/app_localizations.dart';

class DestinationDetailPage extends StatelessWidget {
  const DestinationDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<DestinationDetailBloc>()..add(DestinationDetailRequested(id)),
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
          body: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: _body(context, state, destination, l10n, colors),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, top: 12),
                    child: _FloatingBackButton(l10n: l10n),
                  ),
                ),
              ),
            ],
          ),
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
    final banner = state.failure != null
        ? _failureText(state.failure!, l10n)
        : (state.fromCache && !state.loading ? l10n.offline : null);
    final rows = <Widget>[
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
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              const SizedBox(
                height: 260,
                width: double.infinity,
                child: TaragNetworkImage(
                  imageUrl: null,
                  width: double.infinity,
                  height: 260,
                  placeholderIconSize: 40,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 220, 20, 0),
                child: CatalogGlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            DifficultyChip(difficulty: destination.difficulty),
                            StatusChip(status: destination.accessStatus),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        destination.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        catalogDateLabel(
                          l10n,
                          destination.accessStatusCheckedAt,
                        ),
                        style: catalogMono(colors),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (banner != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(banner, style: muted),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colors.hairline, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < rows.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 20,
                          thickness: 1,
                          color: colors.hairline,
                        ),
                      rows[i],
                    ],
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () =>
                    Navigator.of(context)
                        .pushNamed(AppRouter.checkIn(destination.id)),
                child: Text(l10n.logClimb),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pushNamed(
                  AppRouter.tripRoomNew,
                  arguments: {
                    'destinationId': destination.id,
                    'destinationName': destination.name,
                  },
                ),
                child: Text(l10n.planTrip),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(TaragColors colors, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: catalogMono(colors)),
        const SizedBox(height: 2),
        Text(value, style: catalogMono(colors, color: colors.ink)),
      ],
    );
  }

  Widget _value(TaragColors colors, String value) {
    return Text(value, style: catalogMono(colors, color: colors.ink));
  }
}

class _FloatingBackButton extends StatelessWidget {
  const _FloatingBackButton({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final radius = BorderRadius.circular(14);
    return Semantics(
      button: true,
      label: l10n.back,
      child: Tooltip(
        message: l10n.back,
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: colors.hairline, width: 1),
          ),
          child: InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: radius,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(Icons.arrow_back, size: 20, color: colors.ink),
            ),
          ),
        ),
      ),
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
