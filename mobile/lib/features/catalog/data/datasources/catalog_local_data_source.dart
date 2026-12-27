import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tarag/core/storage/app_database.dart';

class CatalogLocalDataSource {
  CatalogLocalDataSource(this._db);

  final AppDatabase _db;

  Future<List<CachedDestination>> list({
    String? category,
    String? difficulty,
  }) {
    final query = _db.select(_db.cachedDestinations);
    if (category != null) {
      query.where((t) => t.category.equals(category));
    }
    if (difficulty != null) {
      query.where((t) => t.difficulty.equals(difficulty));
    }
    return query.get();
  }

  Future<bool> hasAny() async {
    final row =
        await (_db.select(_db.cachedDestinations)..limit(1)).getSingleOrNull();
    return row != null;
  }

  Future<CachedDestination?> getById(String id) {
    return (_db.select(_db.cachedDestinations)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> deleteById(String id) {
    return (_db.delete(_db.cachedDestinations)..where((t) => t.id.equals(id)))
        .go();
  }

  Future<void> upsert(Map<String, dynamic> destination) async {
    final id = '${destination['id'] ?? ''}';
    final existing = await getById(id);
    final existingPayload = existing == null
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(
            jsonDecode(existing.payload) as Map,
          );
    final payload = {...existingPayload, ...destination};
    _overlayListTrailFields(payload, destination);
    final claimRadiusM = _claimRadiusM(destination, existing);

    await _db.into(_db.cachedDestinations).insertOnConflictUpdate(
          CachedDestinationsCompanion.insert(
            id: id,
            name: destination['name'] as String? ?? existing?.name ?? '',
            category:
                destination['category'] as String? ?? existing?.category ?? '',
            difficulty: destination['difficulty'] as String? ??
                existing?.difficulty ??
                '',
            region: destination['region'] as String? ?? existing?.region ?? '',
            latitude: _asDouble(
              destination['latitude'],
              existing?.latitude ?? 0,
            ),
            longitude: _asDouble(
              destination['longitude'],
              existing?.longitude ?? 0,
            ),
            elevationM: Value(
              _asInt(destination['elevation_m']) ?? existing?.elevationM,
            ),
            claimRadiusM: claimRadiusM,
            accessStatus: Value(
              destination['access_status'] as String? ??
                  existing?.accessStatus ??
                  'unknown',
            ),
            accessStatusCheckedAt: Value(
              destination['access_status_checked_at'] as String? ??
                  existing?.accessStatusCheckedAt,
            ),
            payload: jsonEncode(payload),
            fetchedAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  }

  // List items omit `trail`; copy status fields onto the cached nested trail.
  void _overlayListTrailFields(
    Map<String, dynamic> payload,
    Map<String, dynamic> destination,
  ) {
    if (destination['trail'] is Map) return;
    final existingTrail = payload['trail'];
    if (existingTrail is! Map) return;
    final trail = Map<String, dynamic>.from(existingTrail);
    if (destination.containsKey('access_status')) {
      trail['access_status'] = destination['access_status'];
    }
    if (destination.containsKey('difficulty')) {
      trail['difficulty'] = destination['difficulty'];
    }
    if (destination.containsKey('access_status_checked_at')) {
      trail['access_status_checked_at'] =
          destination['access_status_checked_at'];
    }
    payload['trail'] = trail;
  }

  int _claimRadiusM(
    Map<String, dynamic> destination,
    CachedDestination? existing,
  ) {
    final fromPayload = _asInt(destination['claim_radius_m']);
    if (fromPayload != null) return fromPayload;
    if (existing != null) return existing.claimRadiusM;
    return 0;
  }

  int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return null;
  }

  double _asDouble(Object? value, double fallback) {
    if (value is num) return value.toDouble();
    return fallback;
  }
}
