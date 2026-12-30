import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class CacheEntries extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get payload => text()();
  TextColumn get fetchedAt => text()();

  @override
  Set<Column> get primaryKey => {cacheKey};
}

class CachedDestinations extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get category => text()();
  TextColumn get difficulty => text()();
  TextColumn get region => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  IntColumn get elevationM => integer().nullable()();
  IntColumn get claimRadiusM => integer()();
  TextColumn get accessStatus =>
      text().withDefault(const Constant('unknown'))();
  TextColumn get accessStatusCheckedAt => text().nullable()();
  TextColumn get payload => text()();
  TextColumn get fetchedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedCheckins extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get destinationId => text()();
  TextColumn get method => text()();
  TextColumn get verificationStatus => text()();
  TextColumn get loggedAt => text()();
  IntColumn get awardedPoints => integer().withDefault(const Constant(0))();
  IntColumn get synchronized => integer().withDefault(const Constant(1))();
  TextColumn get uploadState => text().withDefault(const Constant('synced'))();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedSavedDestinations extends Table {
  TextColumn get destinationId => text()();
  TextColumn get savedAt => text()();
  IntColumn get synchronized => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {destinationId};
}

@TableIndex(
  name: 'outbox_mutations_pending',
  columns: {#synchronized, #createdAt},
)
class OutboxMutations extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get feature => text()();
  TextColumn get operation => text()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get payload => text()();
  IntColumn get synchronized => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get expiresAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class QueuedGpsEvidence extends Table {
  TextColumn get idempotencyKey => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get destinationId => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get accuracyM => real()();
  TextColumn get gpsFixAt => text()();
  TextColumn get deviceAt => text()();
  IntColumn get isMock => integer().withDefault(const Constant(0))();
  IntColumn get deviceCompromised => integer().withDefault(const Constant(0))();
  IntColumn get fixCount => integer().withDefault(const Constant(1))();
  IntColumn get dwellSeconds => integer().withDefault(const Constant(0))();
  TextColumn get uploadState =>
      text().withDefault(const Constant('pending_upload'))();
  TextColumn get expiresAt => text()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {idempotencyKey};
}

@DataClassName('OnboardingDraftData')
class OnboardingDrafts extends Table {
  TextColumn get id => text()();
  IntColumn get currentStep => integer()();
  TextColumn get categories => text()();
  TextColumn get difficulties => text()();
  TextColumn get homeRegion => text().nullable()();
  IntColumn get completedLocally => integer().withDefault(const Constant(0))();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    CacheEntries,
    CachedDestinations,
    CachedCheckins,
    CachedSavedDestinations,
    OutboxMutations,
    QueuedGpsEvidence,
    OnboardingDrafts,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.memory() : super(NativeDatabase.memory());

  AppDatabase.open() : super(driftDatabase(name: 'tarag'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(onboardingDrafts);
          }
          if (from < 3) {
            await _addColumnIfMissing(m, cachedCheckins, cachedCheckins.userId);
            await _addColumnIfMissing(
              m,
              outboxMutations,
              outboxMutations.userId,
            );
            await _addColumnIfMissing(
              m,
              queuedGpsEvidence,
              queuedGpsEvidence.userId,
            );
          }
        },
      );

  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn column,
  ) async {
    final rows = await customSelect(
      'PRAGMA table_info(${table.actualTableName})',
    ).get();
    if (rows.any((r) => r.read<String>('name') == column.name)) return;
    await m.addColumn(table, column);
  }

  Future<List<String>> tableNames() async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    ).get();
    return [for (final row in rows) row.read<String>('name')];
  }
}
