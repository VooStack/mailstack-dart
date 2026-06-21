/// Thrown for any non-2xx response from the MailStack API. Carries the HTTP
/// status code and the raw response body (the API's `{error,traceId}` JSON, when
/// present).
class MailStackException implements Exception {
  /// HTTP status code of the failed response.
  final int statusCode;

  /// Raw response body as returned by the API.
  final String body;

  const MailStackException(this.statusCode, this.body);

  @override
  String toString() => body.isEmpty
      ? 'MailStackException: API error $statusCode'
      : 'MailStackException: API error $statusCode: $body';
}
