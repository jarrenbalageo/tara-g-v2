import 'package:tarag/core/storage/app_database.dart';

class OnboardingLocalDataSource {
  OnboardingLocalDataSource(this._db);
  final AppDatabase _db;
  static const rowId = 'local';

  Future<OnboardingDraftData?> read() {
    return (_db.select(_db.onboardingDrafts)
          ..where((t) => t.id.equals(rowId)))
        .getSingleOrNull();
  }

  Future<void> upsert(OnboardingDraftsCompanion row) {
    return _db.into(_db.onboardingDrafts).insertOnConflictUpdate(row);
  }
}
