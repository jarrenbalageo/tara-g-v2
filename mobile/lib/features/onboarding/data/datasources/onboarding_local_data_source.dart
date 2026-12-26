import 'package:drift/drift.dart';
import 'package:tarag/core/storage/app_database.dart';

class OnboardingLocalDataSource {
  OnboardingLocalDataSource(this._db);
  final AppDatabase _db;
  static const rowId = 'local';
  static const completedId = 'completed';

  Future<OnboardingDraftData?> read() {
    return (_db.select(_db.onboardingDrafts)
          ..where((t) => t.id.equals(rowId)))
        .getSingleOrNull();
  }

  Future<void> upsert(OnboardingDraftsCompanion row) {
    return _db.into(_db.onboardingDrafts).insertOnConflictUpdate(row);
  }

  Future<void> clear() {
    return (_db.delete(_db.onboardingDrafts)..where((t) => t.id.equals(rowId)))
        .go();
  }

  Future<bool> hasCompleted() async {
    final row = await (_db.select(_db.onboardingDrafts)
          ..where((t) => t.id.equals(completedId)))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> markCompleted() {
    return upsert(
      OnboardingDraftsCompanion.insert(
        id: completedId,
        currentStep: 4,
        categories: '[]',
        difficulties: '[]',
        completedLocally: const Value(1),
        updatedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }
}
