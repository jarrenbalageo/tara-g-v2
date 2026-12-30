import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/trip_rooms/domain/entities/trip_room.dart';
import 'package:tarag/features/trip_rooms/domain/usecases/trip_room_usecases.dart';
import 'package:tarag/l10n/app_localizations.dart';

String tripFailureText(Failure failure, AppLocalizations l10n) {
  if (failure.code == 'offline') return l10n.offline;
  if (failure.code == 'timeout') return l10n.requestTimedOut;
  return failure.message;
}

class TripRoomsState {
  const TripRoomsState({
    this.loading = true,
    this.rooms = const [],
    this.fromCache = false,
    this.fetchedAt,
    this.failure,
  });

  final bool loading;
  final List<TripRoom> rooms;
  final bool fromCache;
  final DateTime? fetchedAt;
  final Failure? failure;

  TripRoomsState copyWith({
    bool? loading,
    List<TripRoom>? rooms,
    bool? fromCache,
    DateTime? fetchedAt,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return TripRoomsState(
      loading: loading ?? this.loading,
      rooms: rooms ?? this.rooms,
      fromCache: fromCache ?? this.fromCache,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

class TripRoomsCubit extends Cubit<TripRoomsState> {
  TripRoomsCubit({
    required this._getMyRooms,
    required this._create,
    required this._join,
  }) : super(const TripRoomsState());

  final GetMyTripRooms _getMyRooms;
  final CreateTripRoom _create;
  final JoinTripRoom _join;
  StreamSubscription<void>? _changes;

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }

  Future<void> load() async {
    _changes ??= _getMyRooms.changes.listen((_) => load());
    try {
      final cached = await _getMyRooms.cached();
      if (isClosed) return;
      if (cached != null) {
        emit(
          state.copyWith(
            loading: false,
            rooms: cached.$1,
            fromCache: true,
            fetchedAt: cached.$2,
            clearFailure: true,
          ),
        );
      }
      final rooms = await _getMyRooms();
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          rooms: rooms,
          fromCache: false,
          clearFailure: true,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: failure));
    }
  }

  Future<(TripRoom?, Failure?)> join(String token) async {
    try {
      return (await _join(token), null);
    } on Failure catch (failure) {
      return (null, failure);
    }
  }

  Future<(TripRoom?, Failure?)> create({
    required String destinationId,
    required String title,
    required DateTime targetAt,
    required int maxSlots,
    DateTime? inviteExpiresAt,
  }) async {
    try {
      return (
        await _create(
          destinationId: destinationId,
          title: title,
          targetAt: targetAt,
          maxSlots: maxSlots,
          inviteExpiresAt: inviteExpiresAt,
        ),
        null,
      );
    } on Failure catch (failure) {
      return (null, failure);
    }
  }
}

class TripRoomState {
  const TripRoomState({
    this.loading = true,
    this.room,
    this.fromCache = false,
    this.fetchedAt,
    this.failure,
    this.busy = false,
  });

  final bool loading;
  final TripRoom? room;
  final bool fromCache;
  final DateTime? fetchedAt;
  final Failure? failure;
  final bool busy;

  TripRoomState copyWith({
    bool? loading,
    TripRoom? room,
    bool? fromCache,
    DateTime? fetchedAt,
    Failure? failure,
    bool? busy,
    bool clearFailure = false,
  }) {
    return TripRoomState(
      loading: loading ?? this.loading,
      room: room ?? this.room,
      fromCache: fromCache ?? this.fromCache,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      failure: clearFailure ? null : (failure ?? this.failure),
      busy: busy ?? this.busy,
    );
  }
}

class TripRoomCubit extends Cubit<TripRoomState> {
  TripRoomCubit({
    required this._getRoom,
    required this._lock,
    required this._complete,
    required this._cancel,
    required this._leave,
    required this._rotateInvite,
    required this._addAddon,
    required this._selectAddon,
    required this._deselectAddon,
    required this._markAttendance,
    required this._confirmAttendance,
    required this._report,
    required this._block,
  }) : super(const TripRoomState());

  final GetTripRoom _getRoom;
  final LockTripRoom _lock;
  final CompleteTripRoom _complete;
  final CancelTripRoom _cancel;
  final LeaveTripRoom _leave;
  final RotateTripRoomInvite _rotateInvite;
  final AddTripRoomAddon _addAddon;
  final SelectTripRoomAddon _selectAddon;
  final DeselectTripRoomAddon _deselectAddon;
  final MarkTripAttendance _markAttendance;
  final ConfirmTripAttendance _confirmAttendance;
  final ReportTripMember _report;
  final BlockTripUser _block;

  String? get _roomId => state.room?.id;

  Future<void> load(String roomId, {bool force = false}) async {
    try {
      if (!force) {
        final cached = await _getRoom.cached(roomId);
        if (isClosed) return;
        if (cached != null) {
          emit(
            state.copyWith(
              loading: false,
              room: cached.$1,
              fromCache: true,
              fetchedAt: cached.$2,
              clearFailure: true,
            ),
          );
        }
      }
      final room = await _getRoom(roomId);
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          room: room,
          fromCache: false,
          clearFailure: true,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(loading: false, failure: failure));
    }
  }

  Future<void> lock() => _act(() => _lock(_roomId!));

  Future<void> complete() => _act(() => _complete(_roomId!));

  Future<void> cancel() => _act(() => _cancel(_roomId!));

  Future<void> selectAddon(String addonId) =>
      _act(() => _selectAddon(_roomId!, addonId));

  Future<void> deselectAddon(String addonId) =>
      _act(() => _deselectAddon(_roomId!, addonId));

  Future<bool> leave() async {
    if (_roomId == null || state.busy) return false;
    emit(state.copyWith(busy: true));
    try {
      final room = await _leave(_roomId!);
      if (isClosed) return false;
      emit(state.copyWith(busy: false, room: room, clearFailure: true));
      return true;
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(busy: false, failure: failure));
      return false;
    }
  }

  Future<TripRoomInvite?> rotateInvite() async {
    if (_roomId == null || state.busy) return null;
    emit(state.copyWith(busy: true));
    try {
      final invite = await _rotateInvite(_roomId!);
      if (!isClosed) {
        emit(
          state.copyWith(
            busy: false,
            clearFailure: true,
            room: TripRoom.fromJson({
              ...state.room!.toJson(),
              'invite_url': invite.url,
              'invite_expires_at': invite.expiresAt?.toIso8601String(),
            }),
          ),
        );
      }
      return invite;
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(busy: false, failure: failure));
      return null;
    }
  }

  Future<bool> addAddon(String name, int? capacity) async {
    if (_roomId == null || state.busy) return false;
    emit(state.copyWith(busy: true));
    try {
      await _addAddon(_roomId!, name: name, capacity: capacity);
      await _reload();
      return true;
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(busy: false, failure: failure));
      return false;
    }
  }

  Future<void> markAttendance(String userId, String status) async {
    if (_roomId == null || state.busy) return;
    emit(state.copyWith(busy: true));
    try {
      await _markAttendance(_roomId!, userId, status);
      await _reload();
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(busy: false, failure: failure));
    }
  }

  Future<void> confirmAttendance() async {
    if (_roomId == null || state.busy) return;
    emit(state.copyWith(busy: true));
    try {
      await _confirmAttendance(_roomId!);
      await _reload();
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(busy: false, failure: failure));
    }
  }

  Future<bool> report(String userId, String reason) async {
    if (_roomId == null) return false;
    try {
      await _report(_roomId!, userId, reason);
      return true;
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(failure: failure));
      return false;
    }
  }

  Future<bool> block(String userId) async {
    try {
      await _block(userId);
      return true;
    } on Failure catch (failure) {
      if (!isClosed) emit(state.copyWith(failure: failure));
      return false;
    }
  }

  Future<void> _act(Future<TripRoom> Function() action) async {
    if (_roomId == null || state.busy) return;
    emit(state.copyWith(busy: true));
    try {
      final room = await action();
      if (isClosed) return;
      emit(state.copyWith(busy: false, room: room, clearFailure: true));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(busy: false, failure: failure));
    }
  }

  Future<void> _reload() async {
    final room = await _getRoom(_roomId!);
    if (isClosed) return;
    emit(state.copyWith(busy: false, room: room, clearFailure: true));
  }
}
