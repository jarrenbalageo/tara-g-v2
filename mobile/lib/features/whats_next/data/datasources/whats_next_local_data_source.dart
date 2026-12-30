import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';

// Values of CachedSavedDestinations.synchronized.
const _pendingSave = 0;
const _synced = 1;
const _pendingRemoval = 2;
const _lastPickKey = 'whats_next:last_pick';

class WhatsNextLocalDataSource {
  WhatsNextLocalDataSource(this._db);

  final AppDatabase _db;

  Future<void> cacheDestination(Destination destination) async {
    await _db
        .into(_db.cachedDestinations)
        .insertOnConflictUpdate(
          CachedDestinationsCompanion.insert(
            id: destination.id,
            name: destination.name,
            category: destination.category,
            difficulty: destination.difficulty,
            region: destination.region,
            latitude: destination.latitude,
            longitude: destination.longitude,
            elevationM: Value(destination.elevationM),
            claimRadiusM: destination.claimRadiusM ?? 100,
            accessStatus: Value(destination.accessStatus),
            accessStatusCheckedAt: Value(destination.accessStatusCheckedAt),
            payload: jsonEncode(_destinationToJson(destination)),
            fetchedAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  }

  Future<Destination?> readDestination(String id) async {
    final row = await (_db.select(
      _db.cachedDestinations,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final decoded = jsonDecode(row.payload);
    if (decoded is! Map) return null;
    return Destination.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> markSaved(String destinationId, bool saved) async {
    if (saved) {
      await _db
          .into(_db.cachedSavedDestinations)
          .insertOnConflictUpdate(
            CachedSavedDestinationsCompanion.insert(
              destinationId: destinationId,
              savedAt: DateTime.now().toUtc().toIso8601String(),
              synchronized: const Value(_synced),
            ),
          );
    } else {
      await (_db.delete(
        _db.cachedSavedDestinations,
      )..where((t) => t.destinationId.equals(destinationId))).go();
    }
  }

  Future<void> markSavedPending(String destinationId) =>
      _queue(destinationId, _pendingSave);

  Future<void> markUnsavedPending(String destinationId) =>
      _queue(destinationId, _pendingRemoval);

  Future<void> _queue(String destinationId, int state) async {
    await _db
        .into(_db.cachedSavedDestinations)
        .insertOnConflictUpdate(
          CachedSavedDestinationsCompanion.insert(
            destinationId: destinationId,
            savedAt: DateTime.now().toUtc().toIso8601String(),
            synchronized: Value(state),
          ),
        );
  }

  /// Unsynced changes: destination id to whether it should end up saved.
  Future<Map<String, bool>> pendingSaves() async {
    final rows = await (_db.select(
      _db.cachedSavedDestinations,
    )..where((t) => t.synchronized.equals(_synced).not())).get();
    return {
      for (final row in rows)
        row.destinationId: row.synchronized == _pendingSave,
    };
  }

  Future<List<String>> savedIds() async {
    final rows =
        await (_db.select(_db.cachedSavedDestinations)
              ..where((t) => t.synchronized.equals(_pendingRemoval).not())
              ..orderBy([(t) => OrderingTerm.desc(t.savedAt)]))
            .get();
    return [for (final row in rows) row.destinationId];
  }

  /// Replaces synced rows with the server list; unsynced changes win.
  Future<void> replaceSavedIds(List<String> ids) async {
    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await (_db.delete(
        _db.cachedSavedDestinations,
      )..where((t) => t.synchronized.equals(_synced))).go();
      for (var i = 0; i < ids.length; i++) {
        await _db
            .into(_db.cachedSavedDestinations)
            .insert(
              CachedSavedDestinationsCompanion.insert(
                destinationId: ids[i],
                // Keeps the server's newest-first order.
                savedAt: now.subtract(Duration(seconds: i)).toIso8601String(),
                synchronized: const Value(_synced),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
  }

  Future<void> rememberPick(String destinationId) async {
    await _db
        .into(_db.cacheEntries)
        .insertOnConflictUpdate(
          CacheEntriesCompanion.insert(
            cacheKey: _lastPickKey,
            payload: jsonEncode({'id': destinationId}),
            fetchedAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  }

  Future<Destination?> lastPick() async {
    final row = await (_db.select(
      _db.cacheEntries,
    )..where((t) => t.cacheKey.equals(_lastPickKey))).getSingleOrNull();
    if (row == null) return null;
    final decoded = jsonDecode(row.payload);
    return decoded is Map ? readDestination('${decoded['id']}') : null;
  }

  Future<void> clearUserData() async {
    await _db.transaction(() async {
      await _db.delete(_db.cachedSavedDestinations).go();
      await (_db.delete(
        _db.cacheEntries,
      )..where((t) => t.cacheKey.equals(_lastPickKey))).go();
    });
  }

  Map<String, dynamic> _destinationToJson(Destination d) => {
    'id': d.id,
    'name': d.name,
    'slug': d.slug,
    'category': d.category,
    'difficulty': d.difficulty,
    'region': d.region,
    'latitude': d.latitude,
    'longitude': d.longitude,
    'access_status': d.accessStatus,
    'access_status_checked_at': d.accessStatusCheckedAt,
    'elevation_m': d.elevationM,
    'province': d.province,
    'municipality': d.municipality,
    'estimated_duration_minutes': d.estimatedDurationMinutes,
    'jump_off_name': d.jumpOffName,
    'claim_radius_m': d.claimRadiusM,
    if (d.trail != null)
      'trail': {
        'id': d.trail!.id,
        'name': d.trail!.name,
        'difficulty': d.trail!.difficulty,
        'access_status': d.trail!.accessStatus,
        'access_status_source_url': d.trail!.accessStatusSourceUrl,
        'access_status_checked_at': d.trail!.accessStatusCheckedAt,
        'registration_required': d.trail!.registrationRequired,
        'registration_note': d.trail!.registrationNote,
        'guide_required': d.trail!.guideRequired,
        'fees_text': d.trail!.feesText,
      },
  };
}
