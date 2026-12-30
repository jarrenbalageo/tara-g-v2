import 'package:tarag/features/community_sites/domain/entities/community_submission.dart';
import 'package:tarag/features/community_sites/domain/repositories/community_site_repository.dart';

class ListMySubmissions {
  const ListMySubmissions(this._repository);
  final CommunitySiteRepository _repository;

  Future<List<CommunitySubmission>> call() => _repository.mySubmissions();
}

class CheckNearbySites {
  const CheckNearbySites(this._repository);
  final CommunitySiteRepository _repository;

  Future<List<NearbyCandidate>> call({
    required double latitude,
    required double longitude,
    required String category,
  }) => _repository.nearby(
    latitude: latitude,
    longitude: longitude,
    category: category,
  );
}

class SubmitCommunitySite {
  const SubmitCommunitySite(this._repository);
  final CommunitySiteRepository _repository;

  Future<CommunitySubmission> call(SubmissionDraft draft) =>
      _repository.submit(draft);
}

class WithdrawCommunitySubmission {
  const WithdrawCommunitySubmission(this._repository);
  final CommunitySiteRepository _repository;

  Future<CommunitySubmission> call(String id) => _repository.withdraw(id);
}

class ManageSubmissionDraft {
  const ManageSubmissionDraft(this._repository);
  final CommunitySiteRepository _repository;

  Future<SubmissionDraft?> read() => _repository.readDraft();
  Future<void> save(SubmissionDraft draft) => _repository.saveDraft(draft);
  Future<void> clear() => _repository.clearDraft();
}
