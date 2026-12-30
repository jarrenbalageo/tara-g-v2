import 'package:tarag/features/community_sites/domain/entities/community_submission.dart';

abstract class CommunitySiteRepository {
  Future<List<CommunitySubmission>> mySubmissions();

  Future<List<NearbyCandidate>> nearby({
    required double latitude,
    required double longitude,
    required String category,
  });

  Future<CommunitySubmission> submit(SubmissionDraft draft);

  Future<CommunitySubmission> withdraw(String id);

  Future<SubmissionDraft?> readDraft();

  Future<void> saveDraft(SubmissionDraft draft);

  Future<void> clearDraft();
}
