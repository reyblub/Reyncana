/// Typed REST API error supporting 422 field errors, 412 conflicts, and 429 retry hints.
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.code,
    this.fields = const {},
    this.retryAfterSec,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final Map<String, String> fields;
  final int? retryAfterSec;

  bool get isUnauthorized => statusCode == 401;
  bool get isUnverified => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isIdempotencyConflict => statusCode == 409;
  bool get isVersionConflict => statusCode == 412;
  bool get isValidationFailed => statusCode == 422;
  bool get isRateLimited => statusCode == 429;

  @override
  String toString() => message;
}
