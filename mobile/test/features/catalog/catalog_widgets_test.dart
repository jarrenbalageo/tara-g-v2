import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/theme/tarag_theme.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_filter_chips.dart';
import 'package:tarag/features/catalog/presentation/widgets/catalog_header.dart';
import 'package:tarag/features/catalog/presentation/widgets/destination_blob.dart';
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

  testWidgets('DestinationBlob is a 72 square placeholder', (tester) async {
    await tester.pumpWidget(
      _app(const DestinationBlob(destinationId: 'pulag')),
    );
    final size = tester.getSize(find.byType(DestinationBlob));
    expect(size, const Size(72, 72));
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(DestinationBlob),
        matching: find.byType(CustomPaint),
      ),
    );
    expect(paint.foregroundPainter, isNotNull);
    expect(paint.painter, isNull);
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

  testWidgets('CatalogFilterChips select category and clear with All', (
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
    expect(find.text('All'), findsNWidgets(2));
    await tester.tap(find.text('Viewpoint'));
    await tester.pump();
    expect(category, 'viewpoint');
    await tester.tap(find.text('All').first);
    await tester.pump();
    expect(category, isNull);
    await tester.tap(find.text('Technical'));
    await tester.pump();
    expect(difficulty, 'technical');
  });

  testWidgets('DestinationCard shows blob, chips, and last-checked date', (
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
    expect(find.byType(DestinationBlob), findsOneWidget);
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
}
