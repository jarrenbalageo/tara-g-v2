import 'package:tarag/features/trail_twin/domain/entities/trail_twin.dart';

abstract class TrailTwinRepository {
  Future<TrailTwinOverview> load(String period);
  Future<TrailTwinPrivacy> updatePrivacy({
    bool? trailTwinOptIn,
    bool? publicRecaps,
  });
  Future<RecapShareLink> createShare(String period);
}
