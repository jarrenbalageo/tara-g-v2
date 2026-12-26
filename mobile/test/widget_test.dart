import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/main.dart';

void main() {
  testWidgets('foundation shell shows placeholder home', (tester) async {
    await tester.pumpWidget(const TaragApp());
    expect(find.text('taraG'), findsOneWidget);
    expect(find.text('Foundation ready'), findsOneWidget);
  });
}
