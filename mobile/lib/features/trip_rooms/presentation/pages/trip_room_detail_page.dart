import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/trip_rooms/domain/entities/trip_room.dart';
import 'package:tarag/features/trip_rooms/presentation/cubit/trip_room_cubit.dart';
import 'package:tarag/features/trip_rooms/presentation/widgets/trip_room_widgets.dart';
import 'package:tarag/l10n/app_localizations.dart';

class TripRoomDetailPage extends StatelessWidget {
  const TripRoomDetailPage({super.key, required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TripRoomCubit>()..load(roomId),
      child: const _TripRoomDetailView(),
    );
  }
}

class _TripRoomDetailView extends StatelessWidget {
  const _TripRoomDetailView();

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TripRoomCubit>();
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.trips)),
      body: BlocBuilder<TripRoomCubit, TripRoomState>(
        builder: (context, state) {
          final room = state.room;
          if (room == null) {
            if (state.failure != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: TripRoomErrorBanner(failure: state.failure!),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          final isAlive = !room.isTerminal;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              if (state.failure != null) ...[
                TripRoomErrorBanner(failure: state.failure!),
                const SizedBox(height: 16),
              ],
              Row(
                children: [
                  RoomStatusChip(status: room.status),
                  const SizedBox(width: 8),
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
                ],
              ),
              const SizedBox(height: 16),
              Text(
                room.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (room.destination != null) ...[
                const SizedBox(height: 4),
                Text(
                  room.destination!.name,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: colors.inkMuted),
                ),
              ],
              const SizedBox(height: 12),
              Semantics(
                label: '${l10n.tripDate} ${tripDateLabel(room.targetAt)}',
                child: Text(
                  tripDateLabel(room.targetAt),
                  style: catalogMono(colors),
                ),
              ),
              if (room.host != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${l10n.host.toUpperCase()} · ${room.host!.displayName}',
                  style: catalogMono(colors),
                ),
              ],
              if (room.isHost && room.inviteExpiresAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${l10n.inviteExpiry.toUpperCase()} · ${tripDayLabel(room.inviteExpiresAt)}',
                  style: catalogMono(colors),
                ),
              ],
              if (state.fromCache && state.fetchedAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${l10n.lastUpdated} ${catalogDateLabel(l10n, state.fetchedAt!.toIso8601String())}',
                  style: catalogMono(colors),
                ),
              ],
              const SizedBox(height: 20),
              if (room.isHost && isAlive)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (room.status == 'open')
                      OutlinedButton(
                        onPressed: state.busy ? null : cubit.lock,
                        child: Text(l10n.lockRoom),
                      ),
                    OutlinedButton(
                      onPressed: state.busy ? null : cubit.complete,
                      child: Text(l10n.completeRoom),
                    ),
                    OutlinedButton(
                      onPressed: state.busy
                          ? null
                          : () => _confirmCancel(context, cubit),
                      child: Text(l10n.cancelRoom),
                    ),
                    OutlinedButton.icon(
                      onPressed: state.busy
                          ? null
                          : () => _rotate(context, cubit),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: Text(l10n.rotateInvite),
                    ),
                  ],
                ),
              if (!room.isHost &&
                  room.myMembershipStatus == 'joined' &&
                  isAlive) ...[
                if (room.myAttendanceStatus == 'pending')
                  FilledButton(
                    onPressed: state.busy ? null : cubit.confirmAttendance,
                    child: Text(l10n.confirmAttendance),
                  ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: state.busy
                      ? null
                      : () async {
                          if (await cubit.leave()) {
                            if (context.mounted) Navigator.of(context).pop();
                          }
                        },
                  child: Text(l10n.leaveRoom),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.addons.toUpperCase(),
                      semanticsLabel: l10n.addons,
                      style: catalogMono(colors),
                    ),
                  ),
                  if (room.isHost && isAlive)
                    TextButton.icon(
                      onPressed: state.busy
                          ? null
                          : () => showTripSheet(
                              context,
                              builder: (_) => _AddAddonSheet(cubit: cubit),
                            ),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.addAddon),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (room.addons.isEmpty)
                Text(l10n.noRecords, style: TextStyle(color: colors.inkMuted))
              else
                for (final addon in room.addons) ...[
                  _AddonRow(room: room, addon: addon, cubit: cubit),
                  const SizedBox(height: 8),
                ],
              const SizedBox(height: 16),
              Text(
                l10n.members.toUpperCase(),
                semanticsLabel: l10n.members,
                style: catalogMono(colors),
              ),
              const SizedBox(height: 12),
              for (final member in room.members) ...[
                _MemberRow(room: room, member: member, cubit: cubit),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, TripRoomCubit cubit) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cancelRoom),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.cancelRoom),
          ),
        ],
      ),
    );
    if (confirmed == true) await cubit.cancel();
  }

  Future<void> _rotate(BuildContext context, TripRoomCubit cubit) async {
    final invite = await cubit.rotateInvite();
    if (invite == null || !context.mounted) return;
    await Clipboard.setData(ClipboardData(text: invite.url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).inviteCopied)),
    );
  }
}

class _AddonRow extends StatelessWidget {
  const _AddonRow({
    required this.room,
    required this.addon,
    required this.cubit,
  });

  final TripRoom room;
  final TripRoomAddon addon;
  final TripRoomCubit cubit;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(16);
    final full =
        addon.capacity != null && addon.selectedCount >= addon.capacity!;
    final enabled =
        !room.isTerminal &&
        addon.isActive &&
        (addon.selectedByMe || !full) &&
        room.myMembershipStatus == 'joined';
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.hairline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    addon.name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    addon.capacity == null
                        ? '${addon.selectedCount}'
                        : '${addon.selectedCount}/${addon.capacity}',
                    style: catalogMono(colors),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: addon.selectedByMe ? l10n.removeAddon : l10n.selectAddon,
              icon: Icon(addon.selectedByMe ? Icons.check : Icons.add),
              onPressed: !enabled
                  ? null
                  : () => addon.selectedByMe
                        ? cubit.deselectAddon(addon.id)
                        : cubit.selectAddon(addon.id),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.room,
    required this.member,
    required this.cubit,
  });

  final TripRoom room;
  final TripRoomMember member;
  final TripRoomCubit cubit;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final radius = BorderRadius.circular(16);
    final isSelf = room.myUserId != null && member.userId == room.myUserId;
    final initial = member.displayName.isEmpty
        ? '?'
        : member.displayName[0].toUpperCase();
    final attendanceLabel = switch (member.attendanceStatus) {
      'attended' => l10n.attended,
      'absent' => l10n.absent,
      _ => l10n.pending,
    };
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.hairline, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.sunken,
                shape: BoxShape.circle,
                border: Border.all(color: colors.hairline),
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: catalogMono(colors, color: colors.ink),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    [
                      if (member.role == 'host') l10n.host,
                      attendanceLabel,
                    ].join(' · ').toUpperCase(),
                    style: catalogMono(colors),
                  ),
                ],
              ),
            ),
            if (room.isHost && member.role != 'host' && !room.isTerminal) ...[
              IconButton(
                tooltip: l10n.attended,
                icon: const Icon(Icons.check, size: 20),
                onPressed: () =>
                    cubit.markAttendance(member.userId, 'attended'),
              ),
              IconButton(
                tooltip: l10n.absent,
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => cubit.markAttendance(member.userId, 'absent'),
              ),
            ],
            if (!isSelf)
              PopupMenuButton<String>(
                tooltip: '',
                onSelected: (value) {
                  if (value == 'report') {
                    showTripSheet(
                      context,
                      builder: (_) =>
                          _ReportSheet(cubit: cubit, member: member),
                    );
                  } else if (value == 'block') {
                    _confirmBlock(context, cubit, member);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'report',
                    child: Text(l10n.reportMember),
                  ),
                  PopupMenuItem(value: 'block', child: Text(l10n.blockMember)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmBlock(
    BuildContext context,
    TripRoomCubit cubit,
    TripRoomMember member,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.blockMember),
        content: Text(member.displayName),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.blockMember),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    if (await cubit.block(member.userId) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).userBlocked)),
      );
    }
  }
}

class _AddAddonSheet extends StatefulWidget {
  const _AddAddonSheet({required this.cubit});

  final TripRoomCubit cubit;

  @override
  State<_AddAddonSheet> createState() => _AddAddonSheetState();
}

class _AddAddonSheetState extends State<_AddAddonSheet> {
  final _nameController = TextEditingController();
  final _capacityController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          Text(l10n.addAddon, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: l10n.addonName),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _capacityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.capacityLabel),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              if (name.isEmpty) return;
              final capacity = int.tryParse(_capacityController.text.trim());
              final navigator = Navigator.of(context);
              await widget.cubit.addAddon(name, capacity);
              if (mounted) navigator.pop();
            },
            child: Text(l10n.addAddon),
          ),
        ],
      ),
    );
  }
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.cubit, required this.member});

  final TripRoomCubit cubit;
  final TripRoomMember member;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
          Text(
            '${l10n.reportMember} · ${widget.member.displayName}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 3,
            decoration: InputDecoration(labelText: l10n.reportReason),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: colors.statusError)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              final reason = _controller.text.trim();
              if (reason.isEmpty) return;
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              final ok = await widget.cubit.report(
                widget.member.userId,
                reason,
              );
              if (!mounted) return;
              if (ok) {
                navigator.pop();
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.reportSent)),
                );
              } else {
                setState(
                  () => _error = tripFailureText(
                    widget.cubit.state.failure ??
                        const Failure(
                          code: 'validation',
                          message: 'Could not send report.',
                        ),
                    l10n,
                  ),
                );
              }
            },
            child: Text(l10n.reportMember),
          ),
        ],
      ),
    );
  }
}
