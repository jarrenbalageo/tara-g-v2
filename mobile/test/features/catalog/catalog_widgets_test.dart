import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/theme/tarag_theme.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_filter_chips.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_glass_card.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_header.dart';
import 'package:tarag/features/catalog/presentation/widgets/destination_card.dart';
import 'package:tarag/features/catalog/presentation/widgets/difficulty_chip.dart';
import 'package:tarag/features/catalog/presentation/widgets/status_chip.dart';
import 'package:tarag/l10n/app_localizations.dart';

Widget _app(Widget child, {bool dark = false}) {
  return MaterialApp(
    theme: TaragTheme.light(),
    darkTheme: TaragTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('CatalogHeader shows two-tone lines and one semantics header', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const CatalogHeader(primary: 'Discover', secondary: 'trails')),
    );
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('trails'), findsOneWidget);
    expect(find.bySemanticsLabel('Discover trails'), findsOneWidget);
  });

  testWidgets('DifficultyChip repeats terrain icons by difficulty', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const DifficultyChip(difficulty: 'major')));
    expect(find.byIcon(Icons.terrain), findsNWidgets(2));
    expect(find.text('MAJOR'), findsOneWidget);
  });

  testWidgets('StatusChip pairs icon and label for open, closed, unknown', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const StatusChip(status: 'open')));
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    expect(find.text('OPEN'), findsOneWidget);

    await tester.pumpWidget(_app(const StatusChip(status: 'closed')));
    expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
    expect(find.text('CLOSED'), findsOneWidget);

    await tester.pumpWidget(_app(const StatusChip(status: 'unknown')));
    expect(find.byIcon(Icons.help_outline), findsOneWidget);
    expect(find.text('STATUS NOT RECENTLY CHECKED'), findsOneWidget);
    final icon = tester.widget<Icon>(find.byIcon(Icons.help_outline));
    expect(icon.color, TaragColors.light.statusNeutral);
  });

  testWidgets('StatusChip does not throw in an unbounded horizontal parent', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ListView(
          scrollDirection: Axis.horizontal,
          children: const [StatusChip(status: 'unknown')],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(StatusChip), findsOneWidget);
    expect(find.text('STATUS NOT RECENTLY CHECKED'), findsOneWidget);
  });

  testWidgets('CatalogFilterChips select category inline and difficulty via sheet', (
    tester,
  ) async {
    String? category;
    String? difficulty;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            return CatalogFilterChips(
              category: category,
              difficulty: difficulty,
              onCategory: (value) => setState(() => category = value),
              onDifficulty: (value) => setState(() => difficulty = value),
            );
          },
        ),
      ),
    );
    expect(find.text('All'), findsOneWidget);
    expect(find.byIcon(Icons.tune), findsOneWidget);
    expect(find.byKey(const Key('difficulty-filter-active-dot')), findsNothing);

    await tester.ensureVisible(find.text('Viewpoint'));
    await tester.tap(find.text('Viewpoint'));
    await tester.pump();
    expect(category, 'viewpoint');

    await tester.ensureVisible(find.text('All'));
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(category, isNull);

    await tester.tap(find.byTooltip('Difficulty'));
    await tester.pumpAndSettle();
    expect(find.text('Technical'), findsOneWidget);
    await tester.tap(find.text('Technical'));
    await tester.pumpAndSettle();
    expect(difficulty, 'technical');
    expect(find.byKey(const Key('difficulty-filter-active-dot')), findsOneWidget);
  });

  testWidgets('DestinationCard renders showcase layout with chips, placeholder, and arrow', (
    tester,
  ) async {
    const destination = Destination(
      id: '44444444-4444-4444-4444-444444444444',
      name: 'Mount Pinatubo',
      slug: 'mount-pinatubo',
      category: 'peak',
      difficulty: 'major',
      region: 'Region III',
      latitude: 15.142,
      longitude: 120.350,
      accessStatus: 'unknown',
      accessStatusCheckedAt: '2026-09-01T00:00:00Z',
    );
    var tapped = false;
    await tester.pumpWidget(
      _app(
        DestinationCard(destination: destination, onTap: () => tapped = true),
      ),
    );
    final placeholderSize = tester.getSize(find.byType(TaragImagePlaceholder));
    expect(placeholderSize.height, 148);
    expect(find.byType(TaragNetworkImage), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    expect(find.text('Mount Pinatubo'), findsOneWidget);
    expect(find.text('STATUS NOT RECENTLY CHECKED'), findsOneWidget);
    expect(find.text('2026-09-01'), findsOneWidget);
    await tester.tap(find.text('Mount Pinatubo'));
    expect(tapped, isTrue);
  });

  testWidgets('filter chips are at least 48 tall and honor reduced motion',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: TaragTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          );
        },
        home: Scaffold(
          body: CatalogFilterChips(
            category: null,
            difficulty: null,
            onCategory: (_) {},
            onDifficulty: (_) {},
          ),
        ),
      ),
    );
    final chip = tester.getSize(
      find.ancestor(of: find.text('Peak'), matching: find.byType(InkWell)).first,
    );
    expect(chip.height, greaterThanOrEqualTo(48));
    expect(chip.width, greaterThanOrEqualTo(48));
    final containers = tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    expect(containers, isNotEmpty);
    expect(containers.every((c) => c.duration == Duration.zero), isTrue);
  });

  testWidgets('status chip uses dark statusVerified on open', (tester) async {
    await tester.pumpWidget(_app(const StatusChip(status: 'open'), dark: true));
    final icon = tester.widget<Icon>(find.byIcon(Icons.check_circle_outline));
    expect(icon.color, TaragColors.dark.statusVerified);
  });

  testWidgets('CatalogGlassCard blurs by default and falls back when reduced motion is on',
      (tester) async {
    await tester.pumpWidget(
      _app(const CatalogGlassCard(child: Text('Mount Pulag')), dark: true),
    );
    expect(find.byType(BackdropFilter), findsOneWidget);
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(CatalogGlassCard),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.color, TaragColors.dark.glassFill);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('glass-reduced-motion'),
        theme: TaragTheme.light(),
        themeMode: ThemeMode.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          );
        },
        home: const Scaffold(
          body: CatalogGlassCard(child: Text('Mount Pulag')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);
    final fallbackBox = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(CatalogGlassCard),
        matching: find.byType(DecoratedBox),
      ),
    );
    final fallbackDecoration = fallbackBox.decoration as BoxDecoration;
    expect(fallbackDecoration.color, TaragColors.light.surface);
  });
}
