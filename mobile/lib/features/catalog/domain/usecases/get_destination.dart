import 'package:tarag/features/catalog/domain/repositories/catalog_repository.dart';

class GetDestination {
  GetDestination(this._repository);
  final CatalogRepository _repository;

  Stream<CatalogDetailResult> call(String id) => _repository.watchDetail(id);
}
