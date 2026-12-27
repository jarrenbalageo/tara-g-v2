class DestinationTrail {
  const DestinationTrail({
    required this.id,
    required this.name,
    required this.difficulty,
    required this.accessStatus,
    this.accessStatusSourceUrl,
    this.accessStatusCheckedAt,
    this.registrationRequired,
    this.registrationNote,
    this.guideRequired,
    this.feesText,
  });

  factory DestinationTrail.fromJson(Map<String, dynamic> json) {
    return DestinationTrail(
      id: '${json['id'] ?? ''}',
      name: json['name'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      accessStatus: json['access_status'] as String? ?? 'unknown',
      accessStatusSourceUrl: json['access_status_source_url'] as String?,
      accessStatusCheckedAt: json['access_status_checked_at'] as String?,
      registrationRequired: json['registration_required'] as bool?,
      registrationNote: json['registration_note'] as String?,
      guideRequired: json['guide_required'] as bool?,
      feesText: json['fees_text'] as String?,
    );
  }

  final String id;
  final String name;
  final String difficulty;
  final String accessStatus;
  final String? accessStatusSourceUrl;
  final String? accessStatusCheckedAt;
  final bool? registrationRequired;
  final String? registrationNote;
  final bool? guideRequired;
  final String? feesText;
}

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.slug,
    required this.category,
    required this.difficulty,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.accessStatus,
    this.elevationM,
    this.accessStatusCheckedAt,
    this.province,
    this.municipality,
    this.estimatedDurationMinutes,
    this.jumpOffName,
    this.claimRadiusM,
    this.trail,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    final trailRaw = json['trail'];
    return Destination(
      id: '${json['id'] ?? ''}',
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      category: json['category'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      region: json['region'] as String? ?? '',
      elevationM: _asInt(json['elevation_m']),
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      accessStatus: json['access_status'] as String? ?? 'unknown',
      accessStatusCheckedAt: json['access_status_checked_at'] as String?,
      province: json['province'] as String?,
      municipality: json['municipality'] as String?,
      estimatedDurationMinutes: _asInt(json['estimated_duration_minutes']),
      jumpOffName: json['jump_off_name'] as String?,
      claimRadiusM: _asInt(json['claim_radius_m']),
      trail: trailRaw is Map
          ? DestinationTrail.fromJson(Map<String, dynamic>.from(trailRaw))
          : null,
    );
  }

  final String id;
  final String name;
  final String slug;
  final String category;
  final String difficulty;
  final String region;
  final int? elevationM;
  final double latitude;
  final double longitude;
  final String accessStatus;
  final String? accessStatusCheckedAt;
  final String? province;
  final String? municipality;
  final int? estimatedDurationMinutes;
  final String? jumpOffName;
  final int? claimRadiusM;
  final DestinationTrail? trail;
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return 0;
}
