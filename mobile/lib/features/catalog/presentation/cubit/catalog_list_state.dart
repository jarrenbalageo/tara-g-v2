import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';

class CatalogListState {
  const CatalogListState({
    required this.loading,
    required this.items,
    required this.empty,
    required this.fromCache,
    this.failure,
    this.nextCursor,
  });

  const CatalogListState.initial()
      : loading = false,
        items = const [],
        empty = false,
        fromCache = false,
        failure = null,
        nextCursor = null;

  final bool loading;
  final List<Destination> items;
  final bool empty;
  final Failure? failure;
  final bool fromCache;
  final String? nextCursor;

  CatalogListState copyWith({
    bool? loading,
    List<Destination>? items,
    bool? empty,
    Failure? failure,
    bool clearFailure = false,
    bool? fromCache,
    String? nextCursor,
    bool clearNextCursor = false,
  }) {
    return CatalogListState(
      loading: loading ?? this.loading,
      items: items ?? this.items,
      empty: empty ?? this.empty,
      failure: clearFailure ? null : (failure ?? this.failure),
      fromCache: fromCache ?? this.fromCache,
      nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
    );
  }
}
