import 'package:flutter_test/flutter_test.dart';
import 'package:tarag/core/storage/app_database.dart';

void main() {
  test('opens and creates contract tables', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final names = await db.tableNames();
    expect(
      names,
      containsAll([
        'cache_entries',
        'cached_destinations',
        'cached_checkins',
        'cached_saved_destinations',
        'outbox_mutations',
        'queued_gps_evidence',
      ]),
    );
  });
}
