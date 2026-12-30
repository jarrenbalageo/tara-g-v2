import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/features/catalog/presentation/pages/catalog_list_page.dart';
import 'package:tarag/features/leaderboards/presentation/pages/leaderboard_page.dart';
import 'package:tarag/features/track_records/presentation/pages/track_records_page.dart';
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
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.hairline, width: 1)),
        ),
        child: SafeArea(
          top: false,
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
              ],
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
    final fg = selected ? colors.onPill : colors.inkMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: selected ? colors.pill : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(selected ? selectedIcon : icon, size: 20, color: fg),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.labelLarge?.copyWith(color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
