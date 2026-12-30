import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/whats_next/domain/entities/whats_next.dart';
import 'package:tarag/features/whats_next/domain/repositories/whats_next_repository.dart';

class PickWhatsNext {
  const PickWhatsNext(this._repository);

  final WhatsNextRepository _repository;

  Future<WhatsNextPickResult> call(WhatsNextFilter filter) =>
      _repository.pick(filter);
}

class FetchWhatsNextDestination {
  const FetchWhatsNextDestination(this._repository);

  final WhatsNextRepository _repository;

  Future<Destination> call(String id) => _repository.fetchDestination(id);

  Future<Destination?> last() => _repository.lastPick();
}

class SaveWhatsNextDestination {
  const SaveWhatsNextDestination(this._repository);

  final WhatsNextRepository _repository;

  Future<void> call(String id) => _repository.saveDestination(id);
}

class UnsaveWhatsNextDestination {
  const UnsaveWhatsNextDestination(this._repository);

  final WhatsNextRepository _repository;

  Future<void> call(String id) => _repository.unsaveDestination(id);
}

class ListSavedDestinations {
  const ListSavedDestinations(this._repository);

  final WhatsNextRepository _repository;

  Future<List<Destination>> call() => _repository.savedDestinations();

  Future<List<Destination>> cached() =>
      _repository.cachedSavedDestinations();
}
