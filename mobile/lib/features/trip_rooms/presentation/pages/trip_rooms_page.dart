import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/trip_rooms/domain/entities/trip_room.dart';
import 'package:tarag/features/trip_rooms/presentation/cubit/trip_room_cubit.dart';
import 'package:tarag/features/trip_rooms/presentation/widgets/trip_room_widgets.dart';
import 'package:tarag/l10n/app_localizations.dart';

class TripRoomsPage extends StatelessWidget {
  const TripRoomsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TripRoomsCubit>()..load(),
      child: const _TripRoomsView(),
    );
  }
}

class _TripRoomsView extends StatelessWidget {
  const _TripRoomsView();

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TripRoomsCubit>();
    void create() => Navigator.of(context).pushNamed(AppRouter.tripRoomNew);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: Text(l10n.trips),
        actions: [
          IconButton(
            tooltip: l10n.joinTrip,
            icon: const Icon(Icons.link),
            onPressed: () => _join(context, cubit),
          ),
          IconButton(
            tooltip: l10n.createTripRoom,
            icon: const Icon(Icons.add),
            onPressed: create,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocBuilder<TripRoomsCubit, TripRoomsState>(
        builder: (context, state) {
          if (state.loading && state.rooms.isEmpty) {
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
                  TripRoomErrorBanner(
                    failure: state.failure!,
                    cachedAt: state.fromCache ? state.fetchedAt : null,
                  ),
                  const SizedBox(height: 16),
                ],
                if (state.rooms.isEmpty && state.failure == null)
                  _EmptyTrips(onCreate: create),
                for (final room in state.rooms) ...[
                  _RoomCard(room: room),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _join(BuildContext context, TripRoomsCubit cubit) async {
    final id = await showTripSheet<String>(
      context,
      title: AppLocalizations.of(context).joinTrip,
      builder: (_) => _JoinForm(cubit: cubit),
    );
    if (id == null || !context.mounted) return;
    await Navigator.of(context).pushNamed(AppRouter.tripRoom(id));
  }
}

class _EmptyTrips extends StatelessWidget {
  const _EmptyTrips({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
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
            l10n.noTripsYet,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onCreate, child: Text(l10n.planTrip)),
        ],
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room});

  final TripRoom room;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(16);
    final place = room.destination?.name;
    final host = room.host;
    final hostName = room.isHost ? l10n.youLabel : host?.displayName ?? '';
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.hairline),
      ),
      child: InkWell(
        onTap: () =>
            Navigator.of(context).pushNamed(AppRouter.tripRoom(room.id)),
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TaragNetworkImage(
                    imageUrl: null,
                    width: 72,
                    height: 72,
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                    placeholderIconSize: 28,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          room.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium,
                        ),
                        // An untitled room is named after its destination.
                        if (place != null && place != room.title)
                          Text(
                            place,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyLarge?.copyWith(
                              color: colors.inkMuted,
                            ),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          tripDateLabel(context, room.targetAt).toUpperCase(),
                          style: catalogMono(colors),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (host != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TripAvatar(
                          name: host.displayName,
                          url: host.avatarUrl,
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            hostName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            semanticsLabel: '${l10n.host} $hostName',
                            style: text.labelLarge?.copyWith(color: colors.ink),
                          ),
                        ),
                      ],
                    ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      RoomSlots(room: room),
                      RoomStatusChip(status: room.status),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JoinForm extends StatefulWidget {
  const _JoinForm({required this.cubit});

  final TripRoomsCubit cubit;

  @override
  State<_JoinForm> createState() => _JoinFormState();
}

class _JoinFormState extends State<_JoinForm> {
  final _controller = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final token = _controller.text.trim();
    if (token.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final (room, failure) = await widget.cubit.join(token);
    if (!mounted) return;
    if (room != null) {
      Navigator.of(context).pop(room.id);
      return;
    }
    setState(() {
      _busy = false;
      _error = failure == null
          ? null
          : tripFailureText(failure, AppLocalizations.of(context));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          autocorrect: false,
          decoration: tripInputDecoration(
            TaragColors.of(context),
            l10n.inviteLink,
          ).copyWith(errorText: _error, errorMaxLines: 3),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(l10n.joinButton),
        ),
      ],
    );
  }
}
