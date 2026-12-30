sealed class CheckInEvent {
  const CheckInEvent();
}

class CheckInManualRequested extends CheckInEvent {
  const CheckInManualRequested(this.destinationId);

  final String destinationId;
}

class CheckInGpsRequested extends CheckInEvent {
  const CheckInGpsRequested(this.destinationId);

  final String destinationId;
}
