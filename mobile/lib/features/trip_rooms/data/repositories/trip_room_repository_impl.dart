import 'dart:async';

import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/trip_rooms/data/datasources/trip_room_local_data_source.dart';
import 'package:tarag/features/trip_rooms/data/datasources/trip_room_remote_data_source.dart';
import 'package:tarag/features/trip_rooms/domain/entities/trip_room.dart';
import 'package:tarag/features/trip_rooms/domain/repositories/trip_room_repository.dart';

class TripRoomRepositoryImpl implements TripRoomRepository {
  TripRoomRepositoryImpl({required this.remote, required this.local});

  final TripRoomRemoteDataSource remote;
  final TripRoomLocalDataSource local;

  final _changes = StreamController<void>.broadcast();

  // The server returns a raw invite once. Keep it in memory, never on disk.
  final _inviteUrls = <String, String>{};

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<TripRoom>> myRooms({String? status}) async {
    final rooms = _rooms(await remote.list(status: status));
    await local.cacheMyRooms(rooms);
    for (final room in rooms) {
      await local.cacheRoom(room);
    }
    return rooms;
  }

  @override
  Future<TripRoom> room(String id) async {
    final room = TripRoom.fromJson(_data(await remote.get(id)));
    await local.cacheRoom(room);
    return _withInvite(room);
  }

  @override
  Future<TripRoom> create({
    required String destinationId,
    required String title,
    required DateTime targetAt,
    required int maxSlots,
    DateTime? inviteExpiresAt,
  }) async {
    final json = await remote.create({
      'destination_id': destinationId,
      'title': title,
      'target_at': targetAt.toUtc().toIso8601String(),
      'max_slots': maxSlots,
      if (inviteExpiresAt != null)
        'invite_expires_at': inviteExpiresAt.toUtc().toIso8601String(),
    });
    final room = TripRoom.fromJson(_data(json));
    if (room.inviteUrl != null) _inviteUrls[room.id] = room.inviteUrl!;
    await local.cacheRoom(room);
    _changes.add(null);
    return room;
  }

  @override
  Future<TripRoom> lock(String id) => _transition(() => remote.lock(id));

  @override
  Future<TripRoom> complete(String id) =>
      _transition(() => remote.complete(id));

  @override
  Future<TripRoom> cancel(String id) => _transition(() => remote.cancel(id));

  @override
  Future<TripRoom> leave(String id) => _transition(() => remote.leave(id));

  @override
  Future<TripRoom> join(String token) => _transition(() => remote.join(token));

  @override
  Future<TripRoomInvite> rotateInvite(
    String id, {
    DateTime? inviteExpiresAt,
  }) async {
    final json = await remote.rotateInvite(id, {
      if (inviteExpiresAt != null)
        'invite_expires_at': inviteExpiresAt.toUtc().toIso8601String(),
    });
    final invite = TripRoomInvite.fromJson(_data(json));
    _inviteUrls[id] = invite.url;
    return invite;
  }

  @override
  Future<TripRoomAddon> addAddon(
    String roomId, {
    required String name,
    int? capacity,
  }) async {
    final json = await remote.addAddon(roomId, {
      'name': name,
      'capacity': ?capacity,
    });
    return TripRoomAddon.fromJson(_data(json));
  }

  @override
  Future<TripRoom> selectAddon(String roomId, String addonId) =>
      _transition(() => remote.selectAddon(roomId, addonId));

  @override
  Future<TripRoom> deselectAddon(String roomId, String addonId) =>
      _transition(() => remote.deselectAddon(roomId, addonId));

  @override
  Future<void> markAttendance(String roomId, String userId, String status) =>
      remote.markAttendance(roomId, {'user_id': userId, 'status': status});

  @override
  Future<void> confirmAttendance(String roomId, {String? checkinId}) =>
      remote.confirmAttendance(roomId, {'checkin_id': ?checkinId});

  @override
  Future<void> report(String roomId, String reportedUserId, String reason) =>
      remote.report(roomId, {
        'reported_user_id': reportedUserId,
        'reason': reason,
      });

  @override
  Future<void> block(String userId) => remote.block(userId);

  @override
  Future<void> unblock(String userId) => remote.unblock(userId);

  @override
  Future<(TripRoom, DateTime?)?> cachedRoom(String id) async {
    final cached = await local.readRoom(id);
    return cached == null ? null : (_withInvite(cached.$1), cached.$2);
  }

  @override
  Future<(List<TripRoom>, DateTime?)?> cachedMyRooms() => local.readMyRooms();

  @override
  Future<void> clearUserData() => local.clearUserData();

  Future<TripRoom> _transition(
    Future<Map<String, dynamic>> Function() call,
  ) async {
    final room = TripRoom.fromJson(_data(await call()));
    await local.cacheRoom(room);
    _changes.add(null);
    return _withInvite(room);
  }

  TripRoom _withInvite(TripRoom room) {
    final url = _inviteUrls[room.id];
    if (url == null || !room.isHost) return room;
    return TripRoom.fromJson({...room.toJson(), 'invite_url': url});
  }

  List<TripRoom> _rooms(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];
    return [
      for (final item in data)
        if (item is Map) TripRoom.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  Map<String, dynamic> _data(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map) {
      throw const Failure(
        code: 'server_error',
        message: 'Could not load trip room',
      );
    }
    return Map<String, dynamic>.from(data);
  }
}
