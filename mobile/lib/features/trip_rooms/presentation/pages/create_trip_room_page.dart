import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/presentation/cubit/catalog_list_cubit.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_filter_chips.dart';
import 'package:tarag/features/trip_rooms/presentation/cubit/trip_room_cubit.dart';
import 'package:tarag/features/trip_rooms/presentation/widgets/trip_room_widgets.dart';
import 'package:tarag/l10n/app_localizations.dart';

class CreateTripRoomPage extends StatelessWidget {
  const CreateTripRoomPage({
    super.key,
    this.destinationId,
    this.destinationName,
  });

  final String? destinationId;
  final String? destinationName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TripRoomsCubit>(),
      child: _CreateTripRoomView(
        destinationId: destinationId,
        destinationName: destinationName,
      ),
    );
  }
}

class _CreateTripRoomView extends StatefulWidget {
  const _CreateTripRoomView({this.destinationId, this.destinationName});

  final String? destinationId;
  final String? destinationName;

  @override
  State<_CreateTripRoomView> createState() => _CreateTripRoomViewState();
}

class _CreateTripRoomViewState extends State<_CreateTripRoomView> {
  final _titleController = TextEditingController();
  String? _destinationId;
  String? _destinationName;
  late DateTime _dateTime;
  int _slots = 10;
  int _expiryDays = 7;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _destinationId = widget.destinationId;
    _destinationName = widget.destinationName;
    final base = DateTime.now().add(const Duration(days: 7));
    _dateTime = DateTime(base.year, base.month, base.day, 9);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDestination() async {
    final picked = await showTripSheet<Destination>(
      context,
      title: AppLocalizations.of(context).pickDestination,
      builder: (_) => BlocProvider(
        create: (_) => getIt<CatalogListCubit>()..load(),
        child: const _DestinationPicker(),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _destinationId = picked.id;
      _destinationName = picked.name;
    });
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime.isAfter(now) ? _dateTime : now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (time == null || !mounted) return;
    setState(
      () => _dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _submit() async {
    if (_busy || _destinationId == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final title = _titleController.text.trim().isEmpty
        ? (_destinationName ?? '')
        : _titleController.text.trim();
    final (room, failure) = await context.read<TripRoomsCubit>().create(
      destinationId: _destinationId!,
      title: title,
      targetAt: _dateTime,
      maxSlots: _slots,
      inviteExpiresAt: DateTime.now().add(Duration(days: _expiryDays)),
    );
    if (!mounted) return;
    if (room != null) {
      Navigator.of(context).pushReplacementNamed(AppRouter.tripRoom(room.id));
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
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: Text(l10n.planTrip)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          TripRowGroup(
            children: [
              TripInfoRow(
                icon: Icons.place_outlined,
                label: _destinationName ?? l10n.pickDestination,
                onTap: _busy ? null : _pickDestination,
              ),
              TripInfoRow(
                icon: Icons.calendar_today_outlined,
                label: l10n.tripDate,
                value: tripDateLabel(context, _dateTime),
                onTap: _busy ? null : _pickDateTime,
              ),
              _slotsRow(context),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: tripInputDecoration(
              colors,
              l10n.roomTitle,
            ).copyWith(hintText: _destinationName, counterText: ''),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.inviteExpires,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              for (final (days, label) in [
                (1, l10n.expiry24Hours),
                (7, l10n.expiry7Days),
              ])
                Expanded(
                  child: CatalogFilterChip(
                    label: label,
                    selected: _expiryDays == days,
                    onTap: () => setState(() => _expiryDays = days),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 32),
          if (_error != null) ...[
            Semantics(
              liveRegion: true,
              child: Text(_error!, style: TextStyle(color: colors.statusError)),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _destinationId == null || _busy ? null : _submit,
            child: Text(l10n.createTripRoom),
          ),
        ],
      ),
    );
  }

  Widget _slotsRow(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final body = Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      child: Row(
        children: [
          Icon(Icons.group_outlined, size: 20, color: colors.inkMuted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.maxSlots,
              style: body?.copyWith(color: colors.inkMuted),
            ),
          ),
          IconButton(
            tooltip: l10n.fewerSlots,
            onPressed: _busy || _slots <= 2
                ? null
                : () => setState(() => _slots--),
            icon: const Icon(Icons.remove),
          ),
          Semantics(
            liveRegion: true,
            label: '${l10n.maxSlots} $_slots',
            excludeSemantics: true,
            child: Text('$_slots', style: body),
          ),
          IconButton(
            tooltip: l10n.moreSlots,
            onPressed: _busy || _slots >= 100
                ? null
                : () => setState(() => _slots++),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

class _DestinationPicker extends StatelessWidget {
  const _DestinationPicker();

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<CatalogListCubit>();
    return BlocBuilder<CatalogListCubit, CatalogListState>(
      builder: (context, state) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.5,
        child: NotificationListener<ScrollNotification>(
          onNotification: (scroll) {
            if (scroll.metrics.extentAfter < 240) cubit.loadMore();
            return false;
          },
          child: ListView(
            children: [
              for (final destination in state.items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(destination.name),
                  subtitle: Text(
                    destination.region,
                    style: TextStyle(color: colors.inkMuted),
                  ),
                  onTap: () => Navigator.of(context).pop(destination),
                ),
              if (state.failure != null) ...[
                TripRoomErrorBanner(failure: state.failure!),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: cubit.refresh,
                  child: Text(l10n.retrySync),
                ),
              ] else if (state.loading)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: CircularProgressIndicator(color: colors.inkMuted),
                  ),
                )
              else if (state.empty)
                Text(l10n.noRecords, style: TextStyle(color: colors.inkMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
