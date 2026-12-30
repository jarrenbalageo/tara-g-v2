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
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: Text(l10n.trips),
        actions: [
          IconButton(
            tooltip: l10n.joinTrip,
            icon: const Icon(Icons.vpn_key_outlined),
            onPressed: () => showTripSheet(
              context,
              builder: (_) => _JoinSheet(cubit: cubit),
            ),
          ),
          IconButton(
            tooltip: l10n.createTripRoom,
            icon: const Icon(Icons.add),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRouter.tripRoomNew),
          ),
        ],
      ),
      body: BlocBuilder<TripRoomsCubit, TripRoomsState>(
        builder: (context, state) {
          if (state.loading && state.rooms.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.rooms.isEmpty && state.failure != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: TripRoomErrorBanner(failure: state.failure!),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                if (state.failure != null) ...[
                  TripRoomErrorBanner(failure: state.failure!),
                  const SizedBox(height: 16),
                ],
                if (state.fromCache && state.fetchedAt != null) ...[
                  Text(
                    '${l10n.lastUpdated} ${catalogDateLabel(l10n, state.fetchedAt!.toIso8601String())}',
                    style: catalogMono(colors),
                  ),
                  const SizedBox(height: 12),
                ],
                if (state.rooms.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 48),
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
                          l10n.noTripsYet,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.inkMuted),
                        ),
                      ],
                    ),
                  )
                else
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
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room});

  final TripRoom room;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(16);
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.hairline, width: 1),
      ),
      child: InkWell(
        onTap: () =>
            Navigator.of(context).pushNamed(AppRouter.tripRoom(room.id)),
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const TaragNetworkImage(
                imageUrl: null,
                width: 56,
                height: 56,
                borderRadius: BorderRadius.all(Radius.circular(12)),
                placeholderIconSize: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (room.destination != null) room.destination!.name,
                        tripDayLabel(room.targetAt),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.inkMuted),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        RoomStatusChip(status: room.status),
                        Semantics(
                          label:
                              '${room.joinedCount}/${room.maxSlots} ${room.isFull ? l10n.tripFull : ''}',
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.group_outlined,
                                size: 16,
                                color: colors.inkMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${room.joinedCount}/${room.maxSlots}',
                                style: catalogMono(colors),
                              ),
                            ],
                          ),
                        ),
                        if (room.isHost)
                          Text(
                            l10n.host.toUpperCase(),
                            style: catalogMono(colors, color: colors.accentInk),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JoinSheet extends StatefulWidget {
  const _JoinSheet({required this.cubit});

  final TripRoomsCubit cubit;

  @override
  State<_JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends State<_JoinSheet> {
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
      Navigator.of(context).pop();
      if (mounted) {
        Navigator.of(context).pushNamed(AppRouter.tripRoom(room.id));
      }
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
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: 16),
          Text(l10n.joinTrip, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            decoration: InputDecoration(labelText: l10n.inviteLink),
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: colors.statusError)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(l10n.joinButton),
          ),
        ],
      ),
    );
  }
}
