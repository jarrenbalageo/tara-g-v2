import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/di/injection.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/main.dart';

void main() {
  tearDown(() async {
    if (getIt.isRegistered<AppDatabase>()) {
      await getIt<AppDatabase>().close();
    }
    await getIt.reset();
  });

  testWidgets('launch shows Discover when draft unfinished', (tester) async {
    await configureDependencies(database: AppDatabase.memory());
    await tester.pumpWidget(const TaragApp());
    await tester.pumpAndSettle();
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Foundation ready'), findsNothing);
  });
}
