import 'package:tarag/features/catalog/domain/repositories/catalog_repository.dart';

class ListDestinations {
  ListDestinations(this._repository);
  final CatalogRepository _repository;

  Stream<CatalogListResult> call({
    String? category,
    String? difficulty,
    String? cursor,
  }) {
    return _repository.watchList(
      category: category,
      difficulty: difficulty,
      cursor: cursor,
    );
  }
}
