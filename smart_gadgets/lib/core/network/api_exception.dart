class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Object? rawError;

  const ApiException({
    required this.message,
    this.statusCode,
    this.rawError,
  });

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}
