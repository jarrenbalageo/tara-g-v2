import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/main.dart';

void main() {
  testWidgets('placeholder home uses localized title', (tester) async {
    await tester.pumpWidget(const TaragApp());
    expect(find.text('taraG'), findsOneWidget);
  });
}
