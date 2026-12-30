import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarag/core/theme/tarag_colors.dart';
import 'package:tarag/core/theme/tarag_theme.dart';
import 'package:tarag/core/widgets/tarag_network_image.dart';

Widget _app(Widget child, {bool dark = false}) {
  return MaterialApp(
    theme: TaragTheme.light(),
    darkTheme: TaragTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('null or empty imageUrl renders TaragImagePlaceholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const TaragNetworkImage(
          imageUrl: null,
          width: 200,
          height: 140,
        ),
      ),
    );
    expect(find.byType(TaragImagePlaceholder), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.landscape_outlined), findsOneWidget);
    expect(tester.getSize(find.byType(TaragImagePlaceholder)), const Size(200, 140));

    await tester.pumpWidget(
      _app(const TaragNetworkImage(imageUrl: '   ', width: 200, height: 140)),
    );
    expect(find.byType(TaragImagePlaceholder), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('network image error falls back to TaragImagePlaceholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const TaragNetworkImage(
          imageUrl: 'https://example.invalid/missing.jpg',
          width: 200,
          height: 140,
        ),
      ),
    );
    // Test binding returns HTTP 400 for real network requests, triggering errorBuilder.
    await tester.pumpAndSettle();
    expect(find.byType(TaragImagePlaceholder), findsOneWidget);
    expect(find.byIcon(Icons.landscape_outlined), findsOneWidget);
  });

  testWidgets('placeholder uses dark inkMuted token in dark theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const TaragImagePlaceholder(width: 120, height: 80),
        dark: true,
      ),
    );
    final icon = tester.widget<Icon>(find.byIcon(Icons.landscape_outlined));
    expect(icon.color, TaragColors.dark.inkMuted);
  });
}
