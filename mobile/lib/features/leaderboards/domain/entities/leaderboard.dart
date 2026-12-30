class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.displayName,
    this.avatarUrl,
    required this.points,
    required this.verifiedCount,
  });

  final int rank;
  final String userId;
  final String displayName;
  final String? avatarUrl;
  final int points;
  final int verifiedCount;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      userId: '${json['user_id'] ?? ''}',
      displayName: '${json['display_name'] ?? 'Hiker'}',
      avatarUrl: json['avatar_url'] as String?,
      points: (json['points'] as num?)?.toInt() ?? 0,
      verifiedCount: (json['verified_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'rank': rank,
    'user_id': userId,
    'display_name': displayName,
    'avatar_url': avatarUrl,
    'points': points,
    'verified_count': verifiedCount,
  };
}

class LeaderboardSnapshot {
  const LeaderboardSnapshot({
    required this.period,
    required this.scope,
    this.region,
    this.generatedAt,
    this.nextCursor,
    required this.entries,
    this.fromCache = false,
  });

  final String period;
  final String scope;
  final String? region;
  final DateTime? generatedAt;
  final String? nextCursor;
  final List<LeaderboardEntry> entries;
  final bool fromCache;

  factory LeaderboardSnapshot.fromJson(
    Map<String, dynamic> json, {
    bool fromCache = false,
  }) {
    final data = json['data'];
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : const <String, dynamic>{};
    final generatedRaw = meta['generated_at'] as String?;
    return LeaderboardSnapshot(
      period: '${meta['period'] ?? ''}',
      scope: '${meta['scope'] ?? 'global'}',
      region: meta['region'] as String?,
      generatedAt: generatedRaw != null && generatedRaw.isNotEmpty
          ? DateTime.tryParse(generatedRaw)
          : null,
      nextCursor: meta['next_cursor'] as String?,
      entries: [
        if (data is List)
          for (final item in data)
            if (item is Map)
              LeaderboardEntry.fromJson(Map<String, dynamic>.from(item)),
      ],
      fromCache: fromCache,
    );
  }

  Map<String, dynamic> toJson() => {
    'data': [for (final e in entries) e.toJson()],
    'meta': {
      'period': period,
      'scope': scope,
      'region': region,
      'generated_at': generatedAt?.toUtc().toIso8601String(),
      'next_cursor': nextCursor,
    },
  };
}

class MyLeaderboardRank {
  const MyLeaderboardRank({
    required this.period,
    required this.scope,
    this.region,
    this.rank,
    required this.points,
    required this.verifiedCount,
    required this.bestPreviousMonthPoints,
    this.generatedAt,
  });

  final String period;
  final String scope;
  final String? region;
  final int? rank;
  final int points;
  final int verifiedCount;
  final int bestPreviousMonthPoints;
  final DateTime? generatedAt;

  factory MyLeaderboardRank.fromJson(Map<String, dynamic> json) {
    final generatedRaw = json['generated_at'] as String?;
    return MyLeaderboardRank(
      period: '${json['period'] ?? ''}',
      scope: '${json['scope'] ?? 'global'}',
      region: json['region'] as String?,
      rank: (json['rank'] as num?)?.toInt(),
      points: (json['points'] as num?)?.toInt() ?? 0,
      verifiedCount: (json['verified_count'] as num?)?.toInt() ?? 0,
      bestPreviousMonthPoints:
          (json['best_previous_month_points'] as num?)?.toInt() ?? 0,
      generatedAt: generatedRaw != null && generatedRaw.isNotEmpty
          ? DateTime.tryParse(generatedRaw)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'period': period,
    'scope': scope,
    'region': region,
    'rank': rank,
    'points': points,
    'verified_count': verifiedCount,
    'best_previous_month_points': bestPreviousMonthPoints,
    'generated_at': generatedAt?.toUtc().toIso8601String(),
  };
}
