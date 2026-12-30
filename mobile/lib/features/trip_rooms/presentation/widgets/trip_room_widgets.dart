import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
import 'package:tarag/features/trip_rooms/domain/entities/trip_room.dart';
import 'package:tarag/features/trip_rooms/presentation/cubit/trip_room_cubit.dart';
import 'package:tarag/l10n/app_localizations.dart';

class RoomStatusChip extends StatelessWidget {
  const RoomStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final (Color color, IconData icon, String label) = switch (status) {
      'locked' => (colors.statusPending, Icons.lock_outline, l10n.locked),
      'completed' => (
        colors.statusNeutral,
        Icons.flag_outlined,
        l10n.completed,
      ),
      'cancelled' => (
        colors.statusError,
        Icons.cancel_outlined,
        l10n.cancelled,
      ),
      'open' => (
        colors.statusVerified,
        Icons.check_circle_outline,
        l10n.statusOpen,
      ),
      _ => (
        colors.statusNeutral,
        Icons.help_outline,
        l10n.statusNotRecentlyChecked,
      ),
    };
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.hairline, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                label.toUpperCase(),
                style: catalogMono(colors, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RoomSlots extends StatelessWidget {
  const RoomSlots({super.key, required this.room});

  final TripRoom room;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    final count = '${room.joinedCount}/${room.maxSlots}';
    return Semantics(
      label: '${l10n.members} $count${room.isFull ? ', ${l10n.tripFull}' : ''}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.group_outlined, size: 16, color: colors.inkMuted),
          const SizedBox(width: 4),
          Text(count, style: catalogMono(colors, color: colors.ink)),
          if (room.isFull) ...[
            const SizedBox(width: 6),
            Text(l10n.tripFull.toUpperCase(), style: catalogMono(colors)),
          ],
        ],
      ),
    );
  }
}

class TripAvatar extends StatelessWidget {
  const TripAvatar({
    super.key,
    required this.name,
    required this.url,
    this.size = 40,
  });

  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final trimmed = name.trim();
    final initial = Center(
      child: Text(
        trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: catalogMono(
          colors,
          color: colors.ink,
        ).copyWith(letterSpacing: 0, fontSize: size * 0.3),
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: colors.sunken, shape: BoxShape.circle),
        foregroundDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colors.hairline),
        ),
        child: url == null || url!.isEmpty
            ? initial
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => initial,
              ),
      ),
    );
  }
}

/// One surface with hairline dividers between its rows.
class TripRowGroup extends StatelessWidget {
  const TripRowGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.hairline),
      ),
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              Divider(height: 1, thickness: 1, color: colors.hairline),
            child,
          ],
        ],
      ),
    );
  }
}

/// Icon, label and value. The value drops below the label when it won't fit.
class TripInfoRow extends StatelessWidget {
  const TripInfoRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final body = Theme.of(context).textTheme.bodyLarge;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: colors.inkMuted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        Text(
                          label,
                          style: value == null
                              ? body
                              : body?.copyWith(color: colors.inkMuted),
                        ),
                        if (value != null) Text(value!, style: body),
                      ],
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.chevron_right, size: 20, color: colors.inkMuted),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TripRoomErrorBanner extends StatelessWidget {
  const TripRoomErrorBanner({super.key, required this.failure, this.cachedAt});

  final Failure failure;

  /// Set when the page is showing saved data.
  final DateTime? cachedAt;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 20, color: colors.statusError),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tripFailureText(failure, l10n),
                  style: TextStyle(color: colors.statusError),
                ),
                if (cachedAt != null)
                  Text(
                    '${l10n.lastUpdated} ${tripDateLabel(context, cachedAt)}',
                    style: TextStyle(color: colors.inkMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration tripInputDecoration(TaragColors colors, String label) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: colors.border),
  );
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: colors.surface,
    labelStyle: TextStyle(color: colors.inkMuted),
    floatingLabelStyle: TextStyle(color: colors.ink),
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: BorderSide(color: colors.accentInk, width: 1.5),
    ),
  );
}

String tripDateLabel(BuildContext context, DateTime? value) {
  if (value == null) return '';
  final local = value.toLocal();
  final day = MaterialLocalizations.of(context).formatShortDate(local);
  return '$day, ${TimeOfDay.fromDateTime(local).format(context)}';
}

/// Sheet with a handle and title that stays above the keyboard.
Future<T?> showTripSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  final colors = TaragColors.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.hairline,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              builder(context),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<bool> confirmTripAction(
  BuildContext context, {
  required String title,
  String? body,
  required String action,
  String? dismiss,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: TaragColors.of(dialogContext).surface,
      title: Text(title, style: Theme.of(dialogContext).textTheme.titleMedium),
      content: body == null ? null : Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(dismiss ?? AppLocalizations.of(dialogContext).cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed == true;
}
