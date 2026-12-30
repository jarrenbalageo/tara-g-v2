class TrailTwinPrivacy {
  const TrailTwinPrivacy({
    required this.trailTwinOptIn,
    required this.publicRecaps,
  });

  final bool trailTwinOptIn;
  final bool publicRecaps;

  factory TrailTwinPrivacy.fromJson(Map<String, dynamic> json) {
    return TrailTwinPrivacy(
      trailTwinOptIn: json['trail_twin_opt_in'] != false,
      publicRecaps: json['public_recaps'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'trail_twin_opt_in': trailTwinOptIn,
    'public_recaps': publicRecaps,
  };
}

class TrailTwinMatchInfo {
  const TrailTwinMatchInfo({
    required this.displayName,
    this.avatarUrl,
    required this.matchScore,
    this.sharedRegions = const [],
  });

  final String displayName;
  final String? avatarUrl;
  final double matchScore;
  final List<String> sharedRegions;

  factory TrailTwinMatchInfo.fromJson(Map<String, dynamic> json) {
    final twin = json['twin'];
    final twinMap = twin is Map ? Map<String, dynamic>.from(twin) : json;
    final explanation = json['explanation'];
    final regions = explanation is Map && explanation['shared_regions'] is List
        ? explanation['shared_regions'] as List
        : (json['shared_regions'] is List
              ? json['shared_regions'] as List
              : const []);
    return TrailTwinMatchInfo(
      displayName: '${twinMap['display_name'] ?? 'Hiker'}',
      avatarUrl: twinMap['avatar_url'] as String?,
      matchScore: (json['match_score'] as num?)?.toDouble() ?? 0,
      sharedRegions: [for (final r in regions) '$r'],
    );
  }

  Map<String, dynamic> toJson() => {
    'display_name': displayName,
    'avatar_url': avatarUrl,
    'match_score': matchScore,
    'shared_regions': sharedRegions,
  };
}

class QuarterlyRecapData {
  const QuarterlyRecapData({
    required this.period,
    required this.visitCount,
    required this.verifiedCount,
    required this.totalElevationM,
    required this.activityDays,
    required this.minorCount,
    required this.majorCount,
    required this.technicalCount,
    required this.preferredRegions,
    this.twin,
    this.shareCardStatus,
  });

  final String period;
  final int visitCount;
  final int verifiedCount;
  final int totalElevationM;
  final int activityDays;
  final int minorCount;
  final int majorCount;
  final int technicalCount;
  final List<String> preferredRegions;
  final TrailTwinMatchInfo? twin;
  final String? shareCardStatus;

  factory QuarterlyRecapData.fromJson(
    Map<String, dynamic> payload, {
    String? shareCardStatus,
  }) {
    final mix = payload['difficulty_mix'] is Map
        ? Map<String, dynamic>.from(payload['difficulty_mix'] as Map)
        : const <String, dynamic>{};
    final regions = payload['preferred_regions'] is List
        ? [for (final r in payload['preferred_regions'] as List) '$r']
        : const <String>[];
    final twinRaw = payload['twin'];
    return QuarterlyRecapData(
      period: '${payload['period'] ?? ''}',
      visitCount: (payload['visit_count'] as num?)?.toInt() ?? 0,
      verifiedCount: (payload['verified_count'] as num?)?.toInt() ?? 0,
      totalElevationM: (payload['total_elevation_m'] as num?)?.toInt() ?? 0,
      activityDays: (payload['activity_days'] as num?)?.toInt() ?? 0,
      minorCount: (mix['minor'] as num?)?.toInt() ?? 0,
      majorCount: (mix['major'] as num?)?.toInt() ?? 0,
      technicalCount: (mix['technical'] as num?)?.toInt() ?? 0,
      preferredRegions: regions,
      twin: twinRaw is Map
          ? TrailTwinMatchInfo.fromJson(Map<String, dynamic>.from(twinRaw))
          : null,
      shareCardStatus: shareCardStatus,
    );
  }

  Map<String, dynamic> toJson() => {
    'period': period,
    'visit_count': visitCount,
    'verified_count': verifiedCount,
    'total_elevation_m': totalElevationM,
    'activity_days': activityDays,
    'difficulty_mix': {
      'minor': minorCount,
      'major': majorCount,
      'technical': technicalCount,
    },
    'preferred_regions': preferredRegions,
    'twin': twin?.toJson(),
  };
}

class TrailTwinOverview {
  const TrailTwinOverview({
    required this.period,
    required this.twinStatus,
    required this.privacy,
    this.recap,
    this.match,
    this.fromCache = false,
  });

  final String period;
  final String twinStatus;
  final TrailTwinPrivacy privacy;
  final QuarterlyRecapData? recap;
  final TrailTwinMatchInfo? match;
  final bool fromCache;

  TrailTwinOverview copyWith({TrailTwinPrivacy? privacy, bool? fromCache}) {
    return TrailTwinOverview(
      period: period,
      twinStatus: twinStatus,
      privacy: privacy ?? this.privacy,
      recap: recap,
      match: match,
      fromCache: fromCache ?? this.fromCache,
    );
  }
}

class RecapShareLink {
  const RecapShareLink({
    required this.shareUrl,
    required this.shareCardStatus,
    this.expiresAt,
  });

  final String shareUrl;
  final String shareCardStatus;
  final DateTime? expiresAt;
}
