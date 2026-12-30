import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/whats_next/domain/entities/whats_next.dart';

abstract class WhatsNextRepository {
  Future<WhatsNextPickResult> pick(WhatsNextFilter filter);

  Future<Destination> fetchDestination(String id);

  Future<Destination?> lastPick();

  Future<void> saveDestination(String destinationId);

  Future<void> unsaveDestination(String destinationId);

  Future<List<Destination>> savedDestinations();

  Future<List<Destination>> cachedSavedDestinations();
}
