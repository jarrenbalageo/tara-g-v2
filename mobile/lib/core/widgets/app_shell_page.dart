import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/pages/catalog_list_page.dart';
import 'package:tarag/features/leaderboards/presentation/pages/leaderboard_page.dart';
import 'package:tarag/features/track_records/presentation/pages/track_records_page.dart';
import 'package:tarag/features/trip_rooms/presentation/pages/trip_rooms_page.dart';
import 'package:tarag/features/whats_next/presentation/pages/whats_next_page.dart';
import 'package:tarag/l10n/app_localizations.dart';

class AppShellPage extends StatefulWidget {
  const AppShellPage({super.key});

  @override
  State<AppShellPage> createState() => _AppShellPageState();
}

class _AppShellPageState extends State<AppShellPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      body: IndexedStack(
        index: _index,
        children: const [
          CatalogListPage(),
          WhatsNextPage(),
          TrackRecordsPage(),
          LeaderboardPage(),
          TripRoomsPage(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.hairline, width: 1)),
        ),
        child: SafeArea(
          top: false,
          // InkWell needs a Material above the bar's painted background.
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _NavItem(
                      icon: Icons.terrain_outlined,
                      selectedIcon: Icons.terrain,
                      label: l10n.catalogTitle,
                      selected: _index == 0,
                      onTap: () => setState(() => _index = 0),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.explore_outlined,
                      selectedIcon: Icons.explore,
                      label: l10n.whatsNext,
                      selected: _index == 1,
                      onTap: () => setState(() => _index = 1),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.history,
                      selectedIcon: Icons.history,
                      label: l10n.trackRecords,
                      selected: _index == 2,
                      onTap: () => setState(() => _index = 2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.leaderboard_outlined,
                      selectedIcon: Icons.leaderboard,
                      label: l10n.rankings,
                      selected: _index == 3,
                      onTap: () => setState(() => _index = 3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.group_outlined,
                      selectedIcon: Icons.group,
                      label: l10n.trips,
                      selected: _index == 4,
                      onTap: () => setState(() => _index = 4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = TaragColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 32,
                  decoration: BoxDecoration(
                    color: selected ? colors.pill : null,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Icon(
                    selected ? selectedIcon : icon,
                    size: 20,
                    color: selected ? colors.onPill : colors.inkMuted,
                  ),
                ),
                const SizedBox(height: 4),
                // Large text shrinks to the tab width instead of truncating.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 12,
                      color: selected ? colors.ink : colors.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
