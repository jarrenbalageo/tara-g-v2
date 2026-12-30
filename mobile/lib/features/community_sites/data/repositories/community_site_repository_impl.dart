import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/community_sites/data/datasources/community_site_local_data_source.dart';
import 'package:tarag/features/community_sites/data/datasources/community_site_remote_data_source.dart';
import 'package:tarag/features/community_sites/domain/entities/community_submission.dart';
import 'package:tarag/features/community_sites/domain/repositories/community_site_repository.dart';

class CommunitySiteRepositoryImpl implements CommunitySiteRepository {
  CommunitySiteRepositoryImpl({required this.remote, required this.local});

  final CommunitySiteRemoteDataSource remote;
  final CommunitySiteLocalDataSource local;

  @override
  Future<List<CommunitySubmission>> mySubmissions() async {
    final json = await remote.mine();
    final data = json['data'];
    if (data is! List) return const [];
    return [
      for (final item in data)
        if (item is Map)
          CommunitySubmission.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  @override
  Future<List<NearbyCandidate>> nearby({
    required double latitude,
    required double longitude,
    required String category,
  }) async {
    final json = await remote.nearby(
      latitude: latitude,
      longitude: longitude,
      category: category,
    );
    final data = json['data'];
    if (data is! Map) return const [];
    final destinations = data['destinations'];
    final submissions = data['submissions'];
    return [
      if (destinations is List)
        for (final item in destinations)
          if (item is Map)
            NearbyCandidate.fromJson(
              Map<String, dynamic>.from(item),
              isSubmission: false,
            ),
      if (submissions is List)
        for (final item in submissions)
          if (item is Map)
            NearbyCandidate.fromJson(
              Map<String, dynamic>.from(item),
              isSubmission: true,
            ),
    ];
  }

  @override
  Future<CommunitySubmission> submit(SubmissionDraft draft) async {
    final json = await remote.submit(draft);
    final submission = _one(json);
    await local.clearDraft();
    return submission;
  }

  @override
  Future<CommunitySubmission> withdraw(String id) async {
    final json = await remote.withdraw(id);
    return _one(json);
  }

  @override
  Future<SubmissionDraft?> readDraft() => local.readDraft();

  @override
  Future<void> saveDraft(SubmissionDraft draft) => local.saveDraft(draft);

  @override
  Future<void> clearDraft() => local.clearDraft();

  CommunitySubmission _one(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map) {
      throw const Failure(
        code: 'server_error',
        message: 'Could not read submission.',
      );
    }
    return CommunitySubmission.fromJson(Map<String, dynamic>.from(data));
  }
}
