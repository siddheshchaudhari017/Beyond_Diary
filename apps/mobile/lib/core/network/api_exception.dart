/// A failed request, named by the server's error code.
///
/// Screens choose their own translated message for a code. The server's
/// English text is never shown.
class ApiException implements Exception {
  const ApiException(this.code, {this.fields = const {}});

  static const offline = 'OFFLINE';
  static const unauthenticated = 'UNAUTHENTICATED';
  static const conflict = 'CONFLICT';
  static const invalid = 'VALIDATION_ERROR';
  static const rateLimited = 'RATE_LIMITED';
  static const notFound = 'NOT_FOUND';
  static const aiUnavailable = 'AI_UNAVAILABLE';
  static const premiumRequired = 'PREMIUM_REQUIRED';
  static const unavailable = 'SERVICE_UNAVAILABLE';
  static const unknown = 'INTERNAL_ERROR';

  final String code;

  /// Names of the fields the server refused.
  final Set<String> fields;

  @override
  String toString() => 'ApiException($code)';
}
