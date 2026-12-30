import 'package:tarag/features/trail_twin/domain/entities/trail_twin.dart';
import 'package:tarag/features/trail_twin/domain/repositories/trail_twin_repository.dart';

class LoadTrailTwin {
  const LoadTrailTwin(this._repository);
  final TrailTwinRepository _repository;

  Future<TrailTwinOverview> call([String period = 'latest']) =>
      _repository.load(period);
}

class UpdateTrailTwinPrivacy {
  const UpdateTrailTwinPrivacy(this._repository);
  final TrailTwinRepository _repository;

  Future<TrailTwinPrivacy> call({bool? trailTwinOptIn, bool? publicRecaps}) =>
      _repository.updatePrivacy(
        trailTwinOptIn: trailTwinOptIn,
        publicRecaps: publicRecaps,
      );
}

class ShareQuarterlyRecap {
  const ShareQuarterlyRecap(this._repository);
  final TrailTwinRepository _repository;

  Future<RecapShareLink> call(String period) => _repository.createShare(period);
}
