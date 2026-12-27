import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/catalog/domain/usecases/get_destination.dart';
import 'package:tarag/features/catalog/presentation/bloc/destination_detail_event.dart';
import 'package:tarag/features/catalog/presentation/bloc/destination_detail_state.dart';

export 'destination_detail_event.dart';
export 'destination_detail_state.dart';

class DestinationDetailBloc
    extends Bloc<DestinationDetailEvent, DestinationDetailState> {
  DestinationDetailBloc({required this._getDestination})
      : super(const DestinationDetailState.initial()) {
    on<DestinationDetailRequested>(_onRequested);
  }

  final GetDestination _getDestination;

  Future<void> _onRequested(
    DestinationDetailRequested event,
    Emitter<DestinationDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        loading: true,
        empty: false,
        fromCache: false,
        clearFailure: true,
      ),
    );
    try {
      await for (final result in _getDestination(event.id)) {
        if (isClosed) return;
        emit(
          state.copyWith(
            loading: true,
            destination: result.destination,
            empty: false,
            fromCache: result.fromCache,
            clearFailure: true,
          ),
        );
      }
      if (isClosed) return;
      emit(
        state.copyWith(
          loading: false,
          empty: state.destination == null && state.failure == null,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      final notFound = failure.code == 'not_found';
      emit(
        state.copyWith(
          loading: false,
          empty: false,
          fromCache: notFound ? false : state.fromCache,
          clearDestination: notFound || state.destination == null,
          failure: failure,
        ),
      );
    }
  }
}
