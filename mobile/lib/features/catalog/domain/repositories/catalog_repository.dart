import 'package:tarag/features/catalog/domain/entities/destination.dart';

class CatalogListResult {
  const CatalogListResult({
    required this.items,
    required this.fromCache,
    this.nextCursor,
  });

  final List<Destination> items;
  final bool fromCache;
  final String? nextCursor;
}

class CatalogDetailResult {
  const CatalogDetailResult({
    required this.destination,
    required this.fromCache,
  });

  final Destination destination;
  final bool fromCache;
}

abstract class CatalogRepository {
  Stream<CatalogListResult> watchList({
    String? category,
    String? difficulty,
    String? cursor,
  });

  Stream<CatalogDetailResult> watchDetail(String id);
}
