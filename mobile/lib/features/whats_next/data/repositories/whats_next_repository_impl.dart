import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/whats_next/data/datasources/whats_next_local_data_source.dart';
import 'package:tarag/features/whats_next/data/datasources/whats_next_remote_data_source.dart';
import 'package:tarag/features/whats_next/domain/entities/whats_next.dart';
import 'package:tarag/features/whats_next/domain/repositories/whats_next_repository.dart';

class WhatsNextRepositoryImpl implements WhatsNextRepository {
  WhatsNextRepositoryImpl({required this.remote, required this.local});

  final WhatsNextRemoteDataSource remote;
  final WhatsNextLocalDataSource local;

  @override
  Future<WhatsNextPickResult> pick(WhatsNextFilter filter) async {
    final json = await remote.pick(filter);
    return WhatsNextPickResult.fromJson(json);
  }

  @override
  Future<Destination> fetchDestination(String id) async {
    try {
      final json = await remote.fetchDestination(id);
      final data = json['data'];
      if (data is! Map) {
        throw const Failure(
          code: 'server_error',
          message: 'Could not load destination',
        );
      }
      final destination = Destination.fromJson(
        Map<String, dynamic>.from(data),
      );
      await local.cacheDestination(destination);
      return destination;
    } on Failure catch (failure) {
      if (_canFallback(failure)) {
        final cached = await local.readDestination(id);
        if (cached != null) return cached;
      }
      rethrow;
    }
  }

  @override
  Future<void> saveDestination(String destinationId) async {
    await local.markSavedPending(destinationId);
    try {
      await remote.save(destinationId);
      await local.markSaved(destinationId, true);
    } on Failure catch (failure) {
      if (!_canFallback(failure)) rethrow;
    }
  }

  @override
  Future<void> unsaveDestination(String destinationId) async {
    await local.markSaved(destinationId, false);
    try {
      await remote.unsave(destinationId);
    } on Failure catch (failure) {
      if (!_canFallback(failure)) {
        await local.markSaved(destinationId, true);
        rethrow;
      }
    }
  }

  @override
  Future<List<Destination>> savedDestinations() async {
    try {
      final json = await remote.saved();
      final data = json['data'];
      final destinations = <Destination>[];
      if (data is List) {
        for (final item in data) {
          if (item is Map) {
            final destination = Destination.fromJson(
              Map<String, dynamic>.from(item),
            );
            destinations.add(destination);
            await local.cacheDestination(destination);
          }
        }
      }
      await local.replaceSavedIds([for (final d in destinations) d.id]);
      return destinations;
    } on Failure catch (failure) {
      if (_canFallback(failure)) {
        return cachedSavedDestinations();
      }
      rethrow;
    }
  }

  @override
  Future<List<Destination>> cachedSavedDestinations() async {
    final ids = await local.savedIds();
    final destinations = <Destination>[];
    for (final id in ids) {
      final cached = await local.readDestination(id);
      if (cached != null) destinations.add(cached);
    }
    return destinations;
  }

  bool _canFallback(Failure failure) =>
      failure.code == 'offline' || failure.code == 'timeout';
}
