import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';
import 'package:tarag/features/catalog/domain/usecases/list_destinations.dart';
import 'package:tarag/features/catalog/presentation/cubit/catalog_list_state.dart';

export 'catalog_list_state.dart';

class CatalogListCubit extends Cubit<CatalogListState> {
  CatalogListCubit({required this._listDestinations})
      : super(const CatalogListState.initial());

  final ListDestinations _listDestinations;
  String? _category;
  String? _difficulty;
  int _epoch = 0;
  bool _inFlight = false;

  Future<void> load() => _reload(clearItems: true);

  Future<void> refresh() => _reload(clearItems: false);

  Future<void> setCategory(String? category) {
    _category = category;
    return _reload(clearItems: true);
  }

  Future<void> setDifficulty(String? difficulty) {
    _difficulty = difficulty;
    return _reload(clearItems: true);
  }

  Future<void> loadMore() async {
    final cursor = state.nextCursor;
    if (cursor == null || _inFlight) return;

    final epoch = _epoch;
    _inFlight = true;
    emit(state.copyWith(loading: true, clearFailure: true));
    try {
      await for (final result in _listDestinations(
        category: _category,
        difficulty: _difficulty,
        cursor: cursor,
      )) {
        if (isClosed || epoch != _epoch) return;
        if (result.fromCache) continue;
        emit(
          state.copyWith(
            loading: false,
            items: _appended(state.items, result.items),
            empty: false,
            fromCache: false,
            nextCursor: result.nextCursor,
            clearNextCursor: result.nextCursor == null,
            clearFailure: true,
          ),
        );
      }
      if (isClosed || epoch != _epoch) return;
      emit(state.copyWith(loading: false));
    } on Failure catch (failure) {
      if (isClosed || epoch != _epoch) return;
      emit(state.copyWith(loading: false, failure: failure));
    } finally {
      if (epoch == _epoch) _inFlight = false;
    }
  }

  Future<void> _reload({required bool clearItems}) async {
    final epoch = ++_epoch;
    _inFlight = true;
    emit(
      state.copyWith(
        loading: true,
        items: clearItems ? const [] : state.items,
        empty: false,
        clearFailure: true,
        clearNextCursor: clearItems,
      ),
    );
    try {
      await for (final result in _listDestinations(
        category: _category,
        difficulty: _difficulty,
      )) {
        if (isClosed || epoch != _epoch) return;
        emit(
          state.copyWith(
            loading: true,
            items: result.items,
            empty: false,
            fromCache: result.fromCache,
            nextCursor: result.nextCursor,
            clearNextCursor: result.nextCursor == null,
            clearFailure: true,
          ),
        );
      }
      if (isClosed || epoch != _epoch) return;
      emit(
        state.copyWith(
          loading: false,
          empty: state.items.isEmpty && state.failure == null,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed || epoch != _epoch) return;
      emit(
        state.copyWith(
          loading: false,
          empty: false,
          failure: failure,
        ),
      );
    } finally {
      if (epoch == _epoch) _inFlight = false;
    }
  }

  List<Destination> _appended(
    List<Destination> current,
    List<Destination> next,
  ) {
    final seen = {for (final item in current) item.id};
    return [
      ...current,
      for (final item in next)
        if (seen.add(item.id)) item,
    ];
  }
}
