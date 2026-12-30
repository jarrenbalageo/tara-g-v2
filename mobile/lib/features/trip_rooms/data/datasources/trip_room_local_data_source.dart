import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tarag/core/storage/app_database.dart';
import 'package:tarag/features/trip_rooms/domain/entities/trip_room.dart';

class TripRoomLocalDataSource {
  TripRoomLocalDataSource(this._db);

  final AppDatabase _db;

  Future<void> cacheRoom(TripRoom room) =>
      _write('trip_room:${room.id}', room.toJson());

  Future<void> cacheMyRooms(List<TripRoom> rooms) =>
      _write('trip_rooms:mine', [for (final r in rooms) r.toJson()]);

  Future<(TripRoom, DateTime?)?> readRoom(String id) async {
    final entry = await _read('trip_room:$id');
    if (entry == null) return null;
    final (payload, fetchedAt) = entry;
    if (payload is! Map) return null;
    return (TripRoom.fromJson(Map<String, dynamic>.from(payload)), fetchedAt);
  }

  Future<(List<TripRoom>, DateTime?)?> readMyRooms() async {
    final entry = await _read('trip_rooms:mine');
    if (entry == null) return null;
    final (payload, fetchedAt) = entry;
    if (payload is! List) return null;
    return (
      [
        for (final item in payload)
          if (item is Map) TripRoom.fromJson(Map<String, dynamic>.from(item)),
      ],
      fetchedAt,
    );
  }

  Future<void> clearUserData() async {
    await (_db.delete(
      _db.cacheEntries,
    )..where((t) => t.cacheKey.like('trip_room%'))).go();
  }

  Future<void> _write(String key, Object? payload) async {
    await _db
        .into(_db.cacheEntries)
        .insertOnConflictUpdate(
          CacheEntriesCompanion.insert(
            cacheKey: key,
            payload: jsonEncode(payload),
            fetchedAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  }

  Future<(Object?, DateTime?)?> _read(String key) async {
    final row = await (_db.select(
      _db.cacheEntries,
    )..where((t) => t.cacheKey.equals(key))).getSingleOrNull();
    if (row == null) return null;
    return (jsonDecode(row.payload), DateTime.tryParse(row.fetchedAt));
  }
}
