class Failure {
  const Failure({
    required this.code,
    required this.message,
    this.requestId,
    this.fields = const {},
  });

  final String code;
  final String message;
  final String? requestId;
  final Map<String, List<String>> fields;
}
