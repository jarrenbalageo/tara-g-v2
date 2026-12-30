import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/router/app_router.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/domain/usecases/list_destinations.dart';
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
    final colors = TaragColors.of(context);
    final picked = await showModalBottomSheet<Destination>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: StreamBuilder(
            stream: getIt<ListDestinations>()(),
            builder: (context, snapshot) {
              final items = snapshot.data?.items ?? const <Destination>[];
              if (items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final destination = items[index];
                  return ListTile(
                    title: Text(destination.name),
                    subtitle: Text(destination.region),
                    onTap: () => Navigator.of(sheetContext).pop(destination),
                  );
                },
              );
            },
          ),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _destinationId = picked.id;
        _destinationName = picked.name;
      });
    }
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
      appBar: AppBar(title: Text(l10n.createTripRoom)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          OutlinedButton.icon(
            onPressed: _busy ? null : _pickDestination,
            icon: const Icon(Icons.place_outlined, size: 18),
            label: Text(_destinationName ?? l10n.pickDestination),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(labelText: l10n.roomTitle),
          ),
          const SizedBox(height: 16),
          Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colors.hairline),
            ),
            child: InkWell(
              onTap: _busy ? null : _pickDateTime,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 20,
                        color: colors.inkMuted,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.tripDate)),
                      Text(
                        tripDateLabel(_dateTime),
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text(l10n.maxSlots)),
              IconButton(
                tooltip: '-',
                onPressed: _slots <= 2 ? null : () => setState(() => _slots--),
                icon: const Icon(Icons.remove),
              ),
              Semantics(
                liveRegion: true,
                label: '${l10n.maxSlots} $_slots',
                child: Text(
                  '$_slots',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: '+',
                onPressed: _slots >= 100
                    ? null
                    : () => setState(() => _slots++),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RadioGroup<int>(
            groupValue: _expiryDays,
            onChanged: (value) {
              if (value != null) setState(() => _expiryDays = value);
            },
            child: Column(
              children: [
                RadioListTile<int>(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.expiry24Hours),
                  value: 1,
                ),
                RadioListTile<int>(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.expiry7Days),
                  value: 7,
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: colors.statusError)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _destinationId == null || _busy ? null : _submit,
            child: Text(l10n.createTripRoom),
          ),
        ],
      ),
    );
  }
}
