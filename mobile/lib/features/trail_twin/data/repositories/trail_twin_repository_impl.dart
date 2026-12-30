import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/trail_twin/data/datasources/trail_twin_local_data_source.dart';
import 'package:tarag/features/trail_twin/data/datasources/trail_twin_remote_data_source.dart';
import 'package:tarag/features/trail_twin/domain/entities/trail_twin.dart';
import 'package:tarag/features/trail_twin/domain/repositories/trail_twin_repository.dart';

class TrailTwinRepositoryImpl implements TrailTwinRepository {
  TrailTwinRepositoryImpl({required this.remote, required this.local});

  final TrailTwinRemoteDataSource remote;
  final TrailTwinLocalDataSource local;

  @override
  Future<TrailTwinOverview> load(String period) async {
    try {
      final results = await Future.wait([
        remote.getRecap(period),
        remote.getTwin(period),
      ]);
      final recapJson = results[0]['data'];
      final twinJson = results[1]['data'];
      if (recapJson is! Map || twinJson is! Map) {
        throw const Failure(
          code: 'server_error',
          message: 'Could not read Trail Twin recap.',
        );
      }
      final combined = {
        'recap': Map<String, dynamic>.from(recapJson),
        'twin': Map<String, dynamic>.from(twinJson),
      };
      await local.saveCached(combined);
      return _parse(combined, fromCache: false);
    } on Failure catch (failure) {
      if (failure.code == 'offline' || failure.code == 'timeout') {
        final cached = await local.readCached();
        if (cached != null) return _parse(cached, fromCache: true);
      }
      rethrow;
    }
  }

  @override
  Future<TrailTwinPrivacy> updatePrivacy({
    bool? trailTwinOptIn,
    bool? publicRecaps,
  }) async {
    final json = await remote.updatePrivacy(
      trailTwinOptIn: trailTwinOptIn,
      publicRecaps: publicRecaps,
    );
    final data = json['data'];
    if (data is! Map) {
      throw const Failure(
        code: 'server_error',
        message: 'Could not update privacy.',
      );
    }
    return TrailTwinPrivacy.fromJson(Map<String, dynamic>.from(data));
  }

  @override
  Future<RecapShareLink> createShare(String period) async {
    final json = await remote.createShare(period);
    final data = json['data'];
    if (data is! Map) {
      throw const Failure(
        code: 'server_error',
        message: 'Could not create share link.',
      );
    }
    return RecapShareLink(
      shareUrl: '${data['share_url'] ?? ''}',
      shareCardStatus: '${data['share_card_status'] ?? 'pending'}',
      expiresAt: data['expires_at'] is String
          ? DateTime.tryParse(data['expires_at'] as String)
          : null,
    );
  }

  TrailTwinOverview _parse(
    Map<String, dynamic> combined, {
    required bool fromCache,
  }) {
    final recapEnvelope = Map<String, dynamic>.from(combined['recap'] as Map);
    final twinEnvelope = Map<String, dynamic>.from(combined['twin'] as Map);
    final privacyRaw = recapEnvelope['privacy'];
    final privacy = privacyRaw is Map
        ? TrailTwinPrivacy.fromJson(Map<String, dynamic>.from(privacyRaw))
        : const TrailTwinPrivacy(trailTwinOptIn: true, publicRecaps: false);

    final recapObj = recapEnvelope['recap'];
    QuarterlyRecapData? recap;
    if (recapObj is Map && recapObj['payload'] is Map) {
      recap = QuarterlyRecapData.fromJson(
        Map<String, dynamic>.from(recapObj['payload'] as Map),
        shareCardStatus: recapObj['share_card_status'] as String?,
      );
    }

    final matchObj = twinEnvelope['match'];
    final match = matchObj is Map
        ? TrailTwinMatchInfo.fromJson(Map<String, dynamic>.from(matchObj))
        : null;

    return TrailTwinOverview(
      period: '${recapEnvelope['period'] ?? twinEnvelope['period'] ?? ''}',
      twinStatus: '${twinEnvelope['status'] ?? 'not_ready'}',
      privacy: privacy,
      recap: recap,
      match: match,
      fromCache: fromCache,
    );
  }
}
