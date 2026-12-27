sealed class DestinationDetailEvent {
  const DestinationDetailEvent();
}

class DestinationDetailRequested extends DestinationDetailEvent {
  const DestinationDetailRequested(this.id);

  final String id;
}
