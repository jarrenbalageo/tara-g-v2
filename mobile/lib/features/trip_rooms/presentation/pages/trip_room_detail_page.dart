import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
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
      child: _TripRoomDetailView(roomId: roomId),
    );
  }
}

class _TripRoomDetailView extends StatelessWidget {
  const _TripRoomDetailView({required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final cubit = context.read<TripRoomCubit>();
    return BlocBuilder<TripRoomCubit, TripRoomState>(
      builder: (context, state) {
        final room = state.room;
        final Widget body;
        if (room != null) {
          body = RefreshIndicator(
            onRefresh: () => cubit.load(roomId),
            child: _RoomBody(room: room, state: state, cubit: cubit),
          );
        } else if (state.failure != null) {
          body = Padding(
            padding: const EdgeInsets.all(20),
            child: TripRoomErrorBanner(failure: state.failure!),
          );
        } else {
          body = Center(
            child: CircularProgressIndicator(color: colors.inkMuted),
          );
        }
        return Scaffold(
          backgroundColor: colors.bg,
          appBar: AppBar(
            actions: [
              if (room != null)
                _RoomMenu(room: room, busy: state.busy, cubit: cubit),
              const SizedBox(width: 8),
            ],
          ),
          body: body,
        );
      },
    );
  }
}

bool _isGuest(TripRoom room) =>
    !room.isHost && room.myMembershipStatus == 'joined';

/// Holds everything except the one action the room needs next.
class _RoomMenu extends StatelessWidget {
  const _RoomMenu({
    required this.room,
    required this.busy,
    required this.cubit,
  });

  final TripRoom room;
  final bool busy;
  final TripRoomCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = <(String, VoidCallback)>[
      if (room.isHost) ...[
        if (room.status == 'open') ...[
          (l10n.rotateInvite, () => _rotateInvite(context, cubit)),
          (l10n.lockRoom, cubit.lock),
        ],
        (l10n.completeRoom, () => _complete(context, cubit)),
        (l10n.cancelRoom, () => _cancel(context)),
      ] else if (_isGuest(room))
        (l10n.leaveRoom, () => _leave(context)),
    ];
    if (room.isTerminal || actions.isEmpty) return const SizedBox.shrink();
    return PopupMenuButton<VoidCallback>(
      tooltip: l10n.moreActions,
      enabled: !busy,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        for (final (label, action) in actions)
          PopupMenuItem(value: action, child: Text(label)),
      ],
    );
  }

  Future<void> _cancel(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmTripAction(
      context,
      title: '${l10n.cancelRoom}?',
      action: l10n.cancelRoom,
      dismiss: l10n.keepRoom,
    );
    if (confirmed) await cubit.cancel();
  }

  Future<void> _leave(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await confirmTripAction(
      context,
      title: '${l10n.leaveRoom}?',
      action: l10n.leaveRoom,
    );
    if (confirmed && await cubit.leave()) navigator.pop();
  }
}

Future<void> _complete(BuildContext context, TripRoomCubit cubit) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await confirmTripAction(
    context,
    title: '${l10n.completeRoom}?',
    action: l10n.completeRoom,
  );
  if (confirmed) await cubit.complete();
}

Future<void> _rotateInvite(BuildContext context, TripRoomCubit cubit) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await confirmTripAction(
    context,
    title: l10n.rotateInviteTitle,
    body: l10n.rotateInviteBody,
    action: l10n.rotateInvite,
  );
  if (!confirmed) return;
  final invite = await cubit.rotateInvite();
  if (invite != null) await _copyInvite(messenger, l10n, invite.url);
}

Future<void> _copyInvite(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  String url,
) async {
  await Clipboard.setData(ClipboardData(text: url));
  messenger.showSnackBar(SnackBar(content: Text(l10n.inviteCopied)));
}

class _RoomBody extends StatelessWidget {
  const _RoomBody({
    required this.room,
    required this.state,
    required this.cubit,
  });

  final TripRoom room;
  final TripRoomState state;
  final TripRoomCubit cubit;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final headline = Theme.of(context).textTheme.headlineMedium;
    final place = room.destination?.name;
    final canManage = room.isHost && !room.isTerminal;
    final primary = _primaryAction(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        if (state.failure != null) ...[
          TripRoomErrorBanner(
            failure: state.failure!,
            cachedAt: state.fromCache ? state.fetchedAt : null,
          ),
          const SizedBox(height: 16),
        ],
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            RoomStatusChip(status: room.status),
            RoomSlots(room: room),
          ],
        ),
        const SizedBox(height: 16),
        Text(room.title, style: headline),
        if (place != null && place != room.title)
          Text(place, style: headline?.copyWith(color: colors.inkMuted)),
        const SizedBox(height: 20),
        TripRowGroup(
          children: [
            TripInfoRow(
              icon: Icons.calendar_today_outlined,
              label: l10n.tripDate,
              value: tripDateLabel(context, room.targetAt),
            ),
            if (room.isHost &&
                room.status == 'open' &&
                room.inviteExpiresAt != null)
              TripInfoRow(
                icon: Icons.link,
                label: l10n.inviteExpires,
                value: tripDateLabel(context, room.inviteExpiresAt),
              ),
          ],
        ),
        if (primary != null) ...[const SizedBox(height: 16), primary],
        if (room.addons.isNotEmpty || canManage) ...[
          const SizedBox(height: 16),
          _SectionHeader(
            title: l10n.addons,
            action: canManage
                ? IconButton(
                    tooltip: l10n.addAddon,
                    icon: const Icon(Icons.add),
                    onPressed: state.busy
                        ? null
                        : () => showTripSheet<void>(
                            context,
                            title: l10n.addAddon,
                            builder: (_) => _AddAddonForm(cubit: cubit),
                          ),
                  )
                : null,
          ),
          if (room.addons.isNotEmpty)
            TripRowGroup(
              children: [
                for (final addon in room.addons)
                  _AddonRow(
                    room: room,
                    addon: addon,
                    cubit: cubit,
                    busy: state.busy,
                  ),
              ],
            ),
        ],
        const SizedBox(height: 16),
        _SectionHeader(title: l10n.members),
        TripRowGroup(
          children: [
            for (final member in room.members)
              _MemberRow(
                room: room,
                member: member,
                cubit: cubit,
                busy: state.busy,
              ),
          ],
        ),
      ],
    );
  }

  /// Invite while the room is filling, then complete once the trip starts.
  Widget? _primaryAction(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (room.isTerminal) return null;
    if (_isGuest(room) && room.myAttendanceStatus == 'pending') {
      return FilledButton(
        onPressed: state.busy ? null : cubit.confirmAttendance,
        child: Text(l10n.confirmAttendance),
      );
    }
    if (!room.isHost) return null;
    final started = room.targetAt?.isBefore(DateTime.now()) ?? false;
    if (started || room.status != 'open') {
      return FilledButton(
        onPressed: state.busy ? null : () => _complete(context, cubit),
        child: Text(l10n.completeRoom),
      );
    }
    final url = room.inviteUrl;
    return FilledButton.icon(
      onPressed: state.busy
          ? null
          : () => url == null
                ? _rotateInvite(context, cubit)
                : _copyInvite(ScaffoldMessenger.of(context), l10n, url),
      icon: Icon(url == null ? Icons.link : Icons.copy, size: 18),
      label: Text(url == null ? l10n.rotateInvite : l10n.copyInvite),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class _AddonRow extends StatelessWidget {
  const _AddonRow({
    required this.room,
    required this.addon,
    required this.cubit,
    required this.busy,
  });

  final TripRoom room;
  final TripRoomAddon addon;
  final TripRoomCubit cubit;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final full =
        addon.capacity != null && addon.selectedCount >= addon.capacity!;
    final enabled =
        !busy &&
        !room.isTerminal &&
        addon.isActive &&
        (addon.selectedByMe || !full) &&
        room.myMembershipStatus == 'joined';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              addon.name,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            addon.capacity == null
                ? '${addon.selectedCount}'
                : '${addon.selectedCount}/${addon.capacity}',
            style: catalogMono(colors),
          ),
          const SizedBox(width: 4),
          _ToggleIcon(
            tooltip: addon.selectedByMe ? l10n.removeAddon : l10n.selectAddon,
            icon: addon.selectedByMe ? Icons.check : Icons.add,
            selected: addon.selectedByMe,
            onPressed: !enabled
                ? null
                : () => addon.selectedByMe
                      ? cubit.deselectAddon(addon.id)
                      : cubit.selectAddon(addon.id),
          ),
        ],
      ),
    );
  }
}

class _ToggleIcon extends StatelessWidget {
  const _ToggleIcon({
    required this.tooltip,
    required this.icon,
    required this.selected,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return Semantics(
      selected: selected,
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, size: 20),
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: selected ? colors.onPill : colors.ink,
          backgroundColor: selected ? colors.pill : null,
          disabledForegroundColor: selected ? colors.onPill : colors.inkMuted,
          disabledBackgroundColor: selected ? colors.inkMuted : null,
        ),
        onPressed: onPressed,
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.room,
    required this.member,
    required this.cubit,
    required this.busy,
  });

  final TripRoom room;
  final TripRoomMember member;
  final TripRoomCubit cubit;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final isSelf = room.myUserId != null && member.userId == room.myUserId;
    final marksAttendance =
        room.isHost && member.role != 'host' && !room.isTerminal;
    final attendance = switch (member.attendanceStatus) {
      'attended' => (Icons.check, l10n.attended, colors.statusVerified),
      'absent' => (Icons.close, l10n.absent, colors.statusError),
      _ => null,
    };
    Widget mark(String status, String label, IconData icon) => _ToggleIcon(
      tooltip: label,
      icon: icon,
      selected: member.attendanceStatus == status,
      onPressed: busy
          ? null
          : () => cubit.markAttendance(member.userId, status),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            TripAvatar(name: member.displayName, url: member.avatarUrl),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.displayName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (member.role == 'host' || isSelf)
                    Text(
                      [
                        if (member.role == 'host') l10n.host,
                        if (isSelf) l10n.youLabel,
                      ].join(' · ').toUpperCase(),
                      style: catalogMono(colors),
                    ),
                  // The host reads attendance from the buttons instead.
                  if (attendance != null && !marksAttendance)
                    Row(
                      children: [
                        Icon(attendance.$1, size: 16, color: attendance.$3),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            attendance.$2.toUpperCase(),
                            style: catalogMono(colors, color: attendance.$3),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (marksAttendance) ...[
              mark('attended', l10n.attended, Icons.check),
              mark('absent', l10n.absent, Icons.close),
            ],
            if (!isSelf)
              PopupMenuButton<VoidCallback>(
                tooltip: '${l10n.moreActions}: ${member.displayName}',
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: () => _report(context),
                    child: Text(l10n.reportMember),
                  ),
                  PopupMenuItem(
                    value: () => _block(context),
                    child: Text(l10n.blockMember),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _report(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final sent = await showTripSheet<bool>(
      context,
      title: '${l10n.reportMember} ${member.displayName}',
      builder: (_) => _ReportForm(cubit: cubit, userId: member.userId),
    );
    if (sent == true) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportSent)));
    }
  }

  Future<void> _block(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmTripAction(
      context,
      title: '${l10n.blockMember} ${member.displayName}?',
      action: l10n.blockMember,
    );
    if (confirmed && await cubit.block(member.userId)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.userBlocked)));
    }
  }
}

class _AddAddonForm extends StatefulWidget {
  const _AddAddonForm({required this.cubit});

  final TripRoomCubit cubit;

  @override
  State<_AddAddonForm> createState() => _AddAddonFormState();
}

class _AddAddonFormState extends State<_AddAddonForm> {
  final _name = TextEditingController();
  final _capacity = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _capacity.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final saved = await widget.cubit.addAddon(
      name,
      int.tryParse(_capacity.text),
    );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
      return;
    }
    final failure = widget.cubit.state.failure;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          autofocus: true,
          textInputAction: TextInputAction.next,
          decoration: tripInputDecoration(
            colors,
            l10n.addonName,
          ).copyWith(errorText: _error, errorMaxLines: 3),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _capacity,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: tripInputDecoration(colors, l10n.capacityLabel),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(l10n.addAddon),
        ),
      ],
    );
  }
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({required this.cubit, required this.userId});

  final TripRoomCubit cubit;
  final String userId;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _reason.text.trim();
    if (reason.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final sent = await widget.cubit.report(widget.userId, reason);
    if (!mounted) return;
    if (sent) {
      Navigator.of(context).pop(true);
      return;
    }
    final failure = widget.cubit.state.failure;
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
          controller: _reason,
          autofocus: true,
          minLines: 3,
          maxLines: 5,
          decoration: tripInputDecoration(
            TaragColors.of(context),
            l10n.reportReason,
          ).copyWith(errorText: _error, errorMaxLines: 3),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(l10n.reportMember),
        ),
      ],
    );
  }
}
