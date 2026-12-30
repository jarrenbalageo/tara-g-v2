import 'package:tarag/features/track_records/domain/entities/track_record.dart';

abstract class LocationService {
  Future<bool> hasPermission();
  Future<GpsReading?> capture();
}

/// Placeholder until a platform GPS plugin is added; capture stays injectable for tests.
class StubLocationService implements LocationService {
  const StubLocationService();

  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<GpsReading?> capture() async => null;
}
