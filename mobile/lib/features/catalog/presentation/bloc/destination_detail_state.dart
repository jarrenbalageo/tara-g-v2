import 'package:tarag/core/error/failure.dart';
import 'package:tarag/features/catalog/domain/entities/destination.dart';

class DestinationDetailState {
  const DestinationDetailState({
    required this.loading,
    required this.empty,
    required this.fromCache,
    this.destination,
    this.failure,
  });

  const DestinationDetailState.initial()
      : loading = false,
        empty = false,
        fromCache = false,
        destination = null,
        failure = null;

  final bool loading;
  final bool empty;
  final bool fromCache;
  final Destination? destination;
  final Failure? failure;

  DestinationDetailState copyWith({
    bool? loading,
    bool? empty,
    bool? fromCache,
    Destination? destination,
    bool clearDestination = false,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return DestinationDetailState(
      loading: loading ?? this.loading,
      empty: empty ?? this.empty,
      fromCache: fromCache ?? this.fromCache,
      destination:
          clearDestination ? null : (destination ?? this.destination),
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}
