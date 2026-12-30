import 'package:tarag/features/trip_rooms/domain/entities/trip_room.dart';
import 'package:tarag/features/trip_rooms/domain/repositories/trip_room_repository.dart';

class GetMyTripRooms {
  const GetMyTripRooms(this._repository);

  final TripRoomRepository _repository;

  Future<List<TripRoom>> call({String? status}) =>
      _repository.myRooms(status: status);

  Future<(List<TripRoom>, DateTime?)?> cached() => _repository.cachedMyRooms();

  Stream<void> get changes => _repository.changes;
}

class GetTripRoom {
  const GetTripRoom(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoom> call(String id) => _repository.room(id);

  Future<(TripRoom, DateTime?)?> cached(String id) =>
      _repository.cachedRoom(id);
}

class CreateTripRoom {
  const CreateTripRoom(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoom> call({
    required String destinationId,
    required String title,
    required DateTime targetAt,
    required int maxSlots,
    DateTime? inviteExpiresAt,
  }) => _repository.create(
    destinationId: destinationId,
    title: title,
    targetAt: targetAt,
    maxSlots: maxSlots,
    inviteExpiresAt: inviteExpiresAt,
  );
}

class JoinTripRoom {
  const JoinTripRoom(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoom> call(String token) => _repository.join(token);
}

class LockTripRoom {
  const LockTripRoom(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoom> call(String id) => _repository.lock(id);
}

class CompleteTripRoom {
  const CompleteTripRoom(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoom> call(String id) => _repository.complete(id);
}

class CancelTripRoom {
  const CancelTripRoom(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoom> call(String id) => _repository.cancel(id);
}

class LeaveTripRoom {
  const LeaveTripRoom(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoom> call(String id) => _repository.leave(id);
}

class RotateTripRoomInvite {
  const RotateTripRoomInvite(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoomInvite> call(String id, {DateTime? inviteExpiresAt}) =>
      _repository.rotateInvite(id, inviteExpiresAt: inviteExpiresAt);
}

class AddTripRoomAddon {
  const AddTripRoomAddon(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoomAddon> call(
    String roomId, {
    required String name,
    int? capacity,
  }) => _repository.addAddon(roomId, name: name, capacity: capacity);
}

class SelectTripRoomAddon {
  const SelectTripRoomAddon(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoom> call(String roomId, String addonId) =>
      _repository.selectAddon(roomId, addonId);
}

class DeselectTripRoomAddon {
  const DeselectTripRoomAddon(this._repository);

  final TripRoomRepository _repository;

  Future<TripRoom> call(String roomId, String addonId) =>
      _repository.deselectAddon(roomId, addonId);
}

class MarkTripAttendance {
  const MarkTripAttendance(this._repository);

  final TripRoomRepository _repository;

  Future<void> call(String roomId, String userId, String status) =>
      _repository.markAttendance(roomId, userId, status);
}

class ConfirmTripAttendance {
  const ConfirmTripAttendance(this._repository);

  final TripRoomRepository _repository;

  Future<void> call(String roomId, {String? checkinId}) =>
      _repository.confirmAttendance(roomId, checkinId: checkinId);
}

class ReportTripMember {
  const ReportTripMember(this._repository);

  final TripRoomRepository _repository;

  Future<void> call(String roomId, String reportedUserId, String reason) =>
      _repository.report(roomId, reportedUserId, reason);
}

class BlockTripUser {
  const BlockTripUser(this._repository);

  final TripRoomRepository _repository;

  Future<void> call(String userId) => _repository.block(userId);

  Future<void> unblock(String userId) => _repository.unblock(userId);
}
