class TripRoomUserSummary {
  const TripRoomUserSummary({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
  });

  final String userId;
  final String displayName;
  final String? avatarUrl;

  factory TripRoomUserSummary.fromJson(Map<String, dynamic> json) {
    return TripRoomUserSummary(
      userId: '${json['user_id'] ?? ''}',
      displayName: '${json['display_name'] ?? 'Hiker'}',
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

class TripRoomMember {
  const TripRoomMember({
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    required this.role,
    this.joinedAt,
    required this.attendanceStatus,
  });

  final String userId;
  final String displayName;
  final String? avatarUrl;
  final String role;
  final DateTime? joinedAt;
  final String attendanceStatus;

  factory TripRoomMember.fromJson(Map<String, dynamic> json) {
    return TripRoomMember(
      userId: '${json['user_id'] ?? ''}',
      displayName: '${json['display_name'] ?? 'Hiker'}',
      avatarUrl: json['avatar_url'] as String?,
      role: '${json['role'] ?? 'member'}',
      joinedAt: _parseDate(json['joined_at']),
      attendanceStatus: '${json['attendance_status'] ?? 'pending'}',
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'display_name': displayName,
    'avatar_url': avatarUrl,
    'role': role,
    'joined_at': joinedAt?.toIso8601String(),
    'attendance_status': attendanceStatus,
  };
}

class TripRoomAddon {
  const TripRoomAddon({
    required this.id,
    required this.name,
    this.capacity,
    required this.isActive,
    required this.selectedCount,
    required this.selectedByMe,
  });

  final String id;
  final String name;
  final int? capacity;
  final bool isActive;
  final int selectedCount;
  final bool selectedByMe;

  factory TripRoomAddon.fromJson(Map<String, dynamic> json) {
    return TripRoomAddon(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      capacity: (json['capacity'] as num?)?.toInt(),
      isActive: json['is_active'] == true,
      selectedCount: (json['selected_count'] as num?)?.toInt() ?? 0,
      selectedByMe: json['selected_by_me'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'capacity': capacity,
    'is_active': isActive,
    'selected_count': selectedCount,
    'selected_by_me': selectedByMe,
  };
}

class TripRoomAttendance {
  const TripRoomAttendance({
    required this.userId,
    required this.status,
    this.confirmedAt,
    this.checkinId,
  });

  final String userId;
  final String status;
  final DateTime? confirmedAt;
  final String? checkinId;

  factory TripRoomAttendance.fromJson(Map<String, dynamic> json) {
    return TripRoomAttendance(
      userId: '${json['user_id'] ?? ''}',
      status: '${json['status'] ?? 'pending'}',
      confirmedAt: _parseDate(json['confirmed_at']),
      checkinId: json['checkin_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'status': status,
    'confirmed_at': confirmedAt?.toIso8601String(),
    'checkin_id': checkinId,
  };
}

class TripRoomDestination {
  const TripRoomDestination({
    required this.id,
    required this.name,
    required this.slug,
    required this.category,
    required this.difficulty,
    required this.region,
  });

  final String id;
  final String name;
  final String slug;
  final String category;
  final String difficulty;
  final String region;

  factory TripRoomDestination.fromJson(Map<String, dynamic> json) {
    return TripRoomDestination(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      slug: '${json['slug'] ?? ''}',
      category: '${json['category'] ?? ''}',
      difficulty: '${json['difficulty'] ?? ''}',
      region: '${json['region'] ?? ''}',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'slug': slug,
    'category': category,
    'difficulty': difficulty,
    'region': region,
  };
}

class TripRoom {
  const TripRoom({
    required this.id,
    required this.title,
    required this.status,
    this.targetAt,
    required this.maxSlots,
    required this.joinedCount,
    required this.isFull,
    this.inviteExpiresAt,
    this.completedAt,
    this.cancelledAt,
    this.createdAt,
    this.destination,
    this.host,
    required this.isHost,
    this.myMembershipStatus,
    this.myAttendanceStatus,
    this.myUserId,
    this.members = const [],
    this.addons = const [],
    this.attendance = const [],
    this.inviteToken,
    this.inviteUrl,
  });

  final String id;
  final String title;
  final String status;
  final DateTime? targetAt;
  final int maxSlots;
  final int joinedCount;
  final bool isFull;
  final DateTime? inviteExpiresAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final DateTime? createdAt;
  final TripRoomDestination? destination;
  final TripRoomUserSummary? host;
  final bool isHost;
  final String? myMembershipStatus;
  final String? myAttendanceStatus;
  final String? myUserId;
  final List<TripRoomMember> members;
  final List<TripRoomAddon> addons;
  final List<TripRoomAttendance> attendance;
  final String? inviteToken;
  final String? inviteUrl;

  bool get isTerminal => status == 'completed' || status == 'cancelled';

  factory TripRoom.fromJson(Map<String, dynamic> json) {
    final destinationRaw = json['destination'];
    final hostRaw = json['host'];
    return TripRoom(
      id: '${json['id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      status: '${json['status'] ?? 'open'}',
      targetAt: _parseDate(json['target_at']),
      maxSlots: (json['max_slots'] as num?)?.toInt() ?? 0,
      joinedCount: (json['joined_count'] as num?)?.toInt() ?? 0,
      isFull: json['is_full'] == true,
      inviteExpiresAt: _parseDate(json['invite_expires_at']),
      completedAt: _parseDate(json['completed_at']),
      cancelledAt: _parseDate(json['cancelled_at']),
      createdAt: _parseDate(json['created_at']),
      destination: destinationRaw is Map
          ? TripRoomDestination.fromJson(
              Map<String, dynamic>.from(destinationRaw),
            )
          : null,
      host: hostRaw is Map
          ? TripRoomUserSummary.fromJson(Map<String, dynamic>.from(hostRaw))
          : null,
      isHost: json['is_host'] == true,
      myMembershipStatus: json['my_membership_status'] as String?,
      myAttendanceStatus: json['my_attendance_status'] as String?,
      myUserId: json['my_user_id'] as String?,
      members: _list(json['members'], TripRoomMember.fromJson),
      addons: _list(json['addons'], TripRoomAddon.fromJson),
      attendance: _list(json['attendance'], TripRoomAttendance.fromJson),
      inviteToken: json['invite_token'] as String?,
      inviteUrl: json['invite_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'status': status,
    'target_at': targetAt?.toIso8601String(),
    'max_slots': maxSlots,
    'joined_count': joinedCount,
    'is_full': isFull,
    'invite_expires_at': inviteExpiresAt?.toIso8601String(),
    'completed_at': completedAt?.toIso8601String(),
    'cancelled_at': cancelledAt?.toIso8601String(),
    'created_at': createdAt?.toIso8601String(),
    'destination': destination?.toJson(),
    'host': host == null
        ? null
        : {
            'user_id': host!.userId,
            'display_name': host!.displayName,
            'avatar_url': host!.avatarUrl,
          },
    'is_host': isHost,
    'my_membership_status': myMembershipStatus,
    'my_attendance_status': myAttendanceStatus,
    'my_user_id': myUserId,
    'members': [for (final m in members) m.toJson()],
    'addons': [for (final a in addons) a.toJson()],
    'attendance': [for (final a in attendance) a.toJson()],
  };
}

class TripRoomInvite {
  const TripRoomInvite({
    required this.token,
    required this.url,
    this.expiresAt,
  });

  final String token;
  final String url;
  final DateTime? expiresAt;

  factory TripRoomInvite.fromJson(Map<String, dynamic> json) {
    return TripRoomInvite(
      token: '${json['invite_token'] ?? ''}',
      url: '${json['invite_url'] ?? ''}',
      expiresAt: _parseDate(json['invite_expires_at']),
    );
  }
}

DateTime? _parseDate(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) parse) => [
  if (raw is List)
    for (final item in raw)
      if (item is Map) parse(Map<String, dynamic>.from(item)),
];
