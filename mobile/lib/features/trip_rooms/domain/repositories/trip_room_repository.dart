import 'package:tarag/features/trip_rooms/domain/entities/trip_room.dart';

abstract class TripRoomRepository {
  /// Fires after a room is created, joined, left or changes status.
  Stream<void> get changes;

  Future<List<TripRoom>> myRooms({String? status});

  Future<TripRoom> room(String id);

  Future<TripRoom> create({
    required String destinationId,
    required String title,
    required DateTime targetAt,
    required int maxSlots,
    DateTime? inviteExpiresAt,
  });

  Future<TripRoom> lock(String id);

  Future<TripRoom> complete(String id);

  Future<TripRoom> cancel(String id);

  Future<TripRoom> leave(String id);

  Future<TripRoom> join(String token);

  Future<TripRoomInvite> rotateInvite(String id, {DateTime? inviteExpiresAt});

  Future<TripRoomAddon> addAddon(
    String roomId, {
    required String name,
    int? capacity,
  });

  Future<TripRoom> selectAddon(String roomId, String addonId);

  Future<TripRoom> deselectAddon(String roomId, String addonId);

  Future<void> markAttendance(String roomId, String userId, String status);

  Future<void> confirmAttendance(String roomId, {String? checkinId});

  Future<void> report(String roomId, String reportedUserId, String reason);

  Future<void> block(String userId);

  Future<void> unblock(String userId);

  Future<(TripRoom, DateTime?)?> cachedRoom(String id);

  Future<(List<TripRoom>, DateTime?)?> cachedMyRooms();

  Future<void> clearUserData();
}
