import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';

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
              synchronized: const Value(1),
            ),
          );
    } else {
      await (_db.delete(
        _db.cachedSavedDestinations,
      )..where((t) => t.destinationId.equals(destinationId))).go();
    }
  }

  Future<void> markSavedPending(String destinationId) async {
    await _db
        .into(_db.cachedSavedDestinations)
        .insertOnConflictUpdate(
          CachedSavedDestinationsCompanion.insert(
            destinationId: destinationId,
            savedAt: DateTime.now().toUtc().toIso8601String(),
            synchronized: const Value(0),
          ),
        );
  }

  Future<List<String>> savedIds() async {
    final rows = await _db.select(_db.cachedSavedDestinations).get();
    return [for (final row in rows) row.destinationId];
  }

  Future<void> replaceSavedIds(List<String> ids) async {
    await _db.transaction(() async {
      await _db.delete(_db.cachedSavedDestinations).go();
      for (final id in ids) {
        await _db
            .into(_db.cachedSavedDestinations)
            .insert(
              CachedSavedDestinationsCompanion.insert(
                destinationId: id,
                savedAt: DateTime.now().toUtc().toIso8601String(),
                synchronized: const Value(1),
              ),
            );
      }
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
