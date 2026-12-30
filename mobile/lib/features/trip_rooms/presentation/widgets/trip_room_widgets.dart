import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/catalog_format.dart';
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

class TripRoomErrorBanner extends StatelessWidget {
  const TripRoomErrorBanner({super.key, required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 18, color: colors.statusError),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tripFailureText(failure, l10n),
              style: TextStyle(color: colors.statusError),
            ),
          ),
        ],
      ),
    );
  }
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: TaragColors.of(context).hairline,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

String tripDateLabel(DateTime? value) {
  if (value == null) return '';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${value.year}-${two(value.month)}-${two(value.day)} ${two(value.hour)}:${two(value.minute)}';
}

String tripDayLabel(DateTime? value) {
  if (value == null) return '';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${value.year}-${two(value.month)}-${two(value.day)}';
}

void showTripSheet(BuildContext context, {required WidgetBuilder builder}) {
  final colors = TaragColors.of(context);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: builder,
  );
}
