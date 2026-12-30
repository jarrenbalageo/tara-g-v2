class WhatsNextFilter {
  const WhatsNextFilter({
    this.categories = const [],
    this.difficulties = const [],
    this.regions = const [],
    this.maxElevationM,
  });

  final List<String> categories;
  final List<String> difficulties;
  final List<String> regions;
  final int? maxElevationM;

  bool get isEmpty =>
      categories.isEmpty &&
      difficulties.isEmpty &&
      regions.isEmpty &&
      maxElevationM == null;

  Map<String, dynamic> toJson() => {
    if (categories.isNotEmpty) 'categories': categories,
    if (difficulties.isNotEmpty) 'difficulties': difficulties,
    if (regions.isNotEmpty) 'regions': regions,
    if (maxElevationM != null) 'max_elevation_m': maxElevationM,
  };

  WhatsNextFilter copyWith({
    List<String>? categories,
    List<String>? difficulties,
    List<String>? regions,
    int? maxElevationM,
  }) {
    return WhatsNextFilter(
      categories: categories ?? this.categories,
      difficulties: difficulties ?? this.difficulties,
      regions: regions ?? this.regions,
      maxElevationM: maxElevationM ?? this.maxElevationM,
    );
  }
}

class WhatsNextPickResult {
  const WhatsNextPickResult({
    this.destinationId,
    this.eligibleCount = 0,
    this.excludedRecentCount = 0,
    this.accessStatus,
    this.relax = const [],
  });

  final String? destinationId;
  final int eligibleCount;
  final int excludedRecentCount;
  final String? accessStatus;
  final List<String> relax;

  factory WhatsNextPickResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : const <String, dynamic>{};
    return WhatsNextPickResult(
      destinationId: data is Map ? '${data['id'] ?? ''}' : null,
      eligibleCount: (meta['eligible_count'] as num?)?.toInt() ?? 0,
      excludedRecentCount:
          (meta['excluded_recent_count'] as num?)?.toInt() ?? 0,
      accessStatus: meta['access_status'] as String?,
      relax: [
        if (meta['relax'] is List)
          for (final item in meta['relax'] as List) '$item',
      ],
    );
  }
}
