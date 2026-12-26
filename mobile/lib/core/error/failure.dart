class Failure {
  const Failure({required this.code, required this.message, this.requestId});

  final String code;
  final String message;
  final String? requestId;
}
