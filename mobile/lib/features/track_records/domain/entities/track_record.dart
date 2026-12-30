class TrackRecord {
  const TrackRecord({
    required this.id,
    required this.idempotencyKey,
    required this.destinationId,
    this.destinationName,
    required this.method,
    required this.verificationStatus,
    required this.loggedAt,
    this.awardedPoints = 0,
    this.distanceM,
    this.rejectionCode,
    this.reviewReason,
    this.uploadState = 'synced',
  });

  factory TrackRecord.fromJson(Map<String, dynamic> json) {
    return TrackRecord(
      id: '${json['id'] ?? json['idempotency_key'] ?? ''}',
      idempotencyKey: '${json['idempotency_key'] ?? json['id'] ?? ''}',
      destinationId: '${json['destination_id'] ?? ''}',
      destinationName: json['destination_name'] as String?,
      method: '${json['method'] ?? 'manual'}',
      verificationStatus: '${json['verification_status'] ?? 'pending'}',
      loggedAt: DateTime.parse(
        '${json['logged_at'] ?? DateTime.now().toUtc().toIso8601String()}',
      ),
      awardedPoints: _asInt(json['awarded_points']) ?? 0,
      distanceM: _asDouble(json['distance_m']),
      rejectionCode: json['rejection_code'] as String?,
      reviewReason: json['review_reason'] as String?,
      uploadState: '${json['upload_state'] ?? 'synced'}',
    );
  }

  final String id;
  final String idempotencyKey;
  final String destinationId;
  final String? destinationName;
  final String method;
  final String verificationStatus;
  final DateTime loggedAt;
  final int awardedPoints;
  final double? distanceM;
  final String? rejectionCode;
  final String? reviewReason;
  final String uploadState;

  bool get isPending => uploadState == 'pending_upload';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'idempotency_key': idempotencyKey,
      'destination_id': destinationId,
      'destination_name': destinationName,
      'method': method,
      'verification_status': verificationStatus,
      'logged_at': loggedAt.toUtc().toIso8601String(),
      'awarded_points': awardedPoints,
      'distance_m': distanceM,
      'rejection_code': rejectionCode,
      'review_reason': reviewReason,
      'upload_state': uploadState,
    };
  }
}

class TrackRecordStats {
  const TrackRecordStats({
    required this.verifiedCount,
    required this.manualCount,
    required this.currentMonthPoints,
    required this.totalPoints,
  });

  factory TrackRecordStats.fromJson(Map<String, dynamic> json) {
    return TrackRecordStats(
      verifiedCount: _asInt(json['verified_count']) ?? 0,
      manualCount: _asInt(json['manual_count']) ?? 0,
      currentMonthPoints: _asInt(json['current_month_points']) ?? 0,
      totalPoints: _asInt(json['total_points']) ?? 0,
    );
  }

  final int verifiedCount;
  final int manualCount;
  final int currentMonthPoints;
  final int totalPoints;
}

class GpsReading {
  const GpsReading({
    required this.latitude,
    required this.longitude,
    required this.accuracyM,
    required this.gpsFixAt,
    required this.deviceAt,
    this.isMock = false,
    this.deviceCompromised = false,
    this.fixCount = 1,
    this.dwellSeconds = 0,
  });

  final double latitude;
  final double longitude;
  final double accuracyM;
  final DateTime gpsFixAt;
  final DateTime deviceAt;
  final bool isMock;
  final bool deviceCompromised;
  final int fixCount;
  final int dwellSeconds;
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}

double? _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return null;
}
