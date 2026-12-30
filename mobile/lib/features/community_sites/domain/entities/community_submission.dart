class NearbyCandidate {
  const NearbyCandidate({
    required this.id,
    required this.name,
    required this.distanceM,
    this.isSubmission = false,
  });

  final String id;
  final String name;
  final double distanceM;
  final bool isSubmission;

  factory NearbyCandidate.fromJson(
    Map<String, dynamic> json, {
    required bool isSubmission,
  }) {
    return NearbyCandidate(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      distanceM: (json['distance_m'] as num?)?.toDouble() ?? 0,
      isSubmission: isSubmission,
    );
  }
}

class CommunitySubmission {
  const CommunitySubmission({
    required this.id,
    required this.name,
    required this.category,
    required this.region,
    required this.status,
    this.latitude,
    this.longitude,
    this.elevationM,
    this.notes,
    this.difficulty,
    this.gpxStatus,
    this.gpxDistanceM,
    this.verifiedVisitCount = 0,
    this.eligibleForReview = false,
    this.possibleDuplicateName,
    this.createdAt,
  });

  final String id;
  final String name;
  final String category;
  final String region;
  final String status;
  final double? latitude;
  final double? longitude;
  final int? elevationM;
  final String? notes;
  final String? difficulty;
  final String? gpxStatus;
  final int? gpxDistanceM;
  final int verifiedVisitCount;
  final bool eligibleForReview;
  final String? possibleDuplicateName;
  final DateTime? createdAt;

  factory CommunitySubmission.fromJson(Map<String, dynamic> json) {
    final dup = json['possible_duplicate'];
    return CommunitySubmission(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      category: '${json['category'] ?? ''}',
      region: '${json['region'] ?? ''}',
      status: '${json['status'] ?? 'pending'}',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      elevationM: (json['elevation_m'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      difficulty: json['difficulty'] as String?,
      gpxStatus: json['gpx_status'] as String?,
      gpxDistanceM: (json['gpx_distance_m'] as num?)?.toInt(),
      verifiedVisitCount: (json['verified_visit_count'] as num?)?.toInt() ?? 0,
      eligibleForReview: json['eligible_for_review'] == true,
      possibleDuplicateName: dup is Map ? dup['name'] as String? : null,
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}

class GpxAttachment {
  const GpxAttachment({required this.name, required this.bytes});

  static const maxBytes = 5 * 1024 * 1024;

  final String name;
  final List<int> bytes;
}

class SubmissionDraft {
  const SubmissionDraft({
    this.name = '',
    this.category = 'peak',
    this.region = 'CAR',
    this.latitude = '',
    this.longitude = '',
    this.elevation = '',
    this.notes = '',
    this.difficulty,
    this.registrationRequired,
    this.registrationNote = '',
    this.guideRequired,
    this.fees = '',
    this.accessStatus,
    this.gpx,
    this.idempotencyKey,
  });

  final String name;
  final String category;
  final String region;
  final String latitude;
  final String longitude;
  final String elevation;
  final String notes;
  final String? difficulty;
  final bool? registrationRequired;
  final String registrationNote;
  final bool? guideRequired;
  final String fees;
  final String? accessStatus;

  /// Not saved with the draft.
  final GpxAttachment? gpx;

  /// Stable for this draft, so a retry after a lost response cannot duplicate it.
  final String? idempotencyKey;

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'region': region,
    'latitude': latitude,
    'longitude': longitude,
    'elevation': elevation,
    'notes': notes,
    'difficulty': difficulty,
    'registration_required': registrationRequired,
    'registration_note': registrationNote,
    'guide_required': guideRequired,
    'fees': fees,
    'access_status': accessStatus,
    'idempotency_key': idempotencyKey,
  };

  factory SubmissionDraft.fromJson(Map<String, dynamic> json) {
    return SubmissionDraft(
      name: '${json['name'] ?? ''}',
      category: '${json['category'] ?? 'peak'}',
      region: '${json['region'] ?? 'CAR'}',
      latitude: '${json['latitude'] ?? ''}',
      longitude: '${json['longitude'] ?? ''}',
      elevation: '${json['elevation'] ?? ''}',
      notes: '${json['notes'] ?? ''}',
      difficulty: json['difficulty'] as String?,
      registrationRequired: json['registration_required'] as bool?,
      registrationNote: '${json['registration_note'] ?? ''}',
      guideRequired: json['guide_required'] as bool?,
      fees: '${json['fees'] ?? ''}',
      accessStatus: json['access_status'] as String?,
      idempotencyKey: json['idempotency_key'] as String?,
    );
  }
}
