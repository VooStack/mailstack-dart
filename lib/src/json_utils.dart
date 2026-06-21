/// Internal JSON helpers shared by the model classes. Not exported from the
/// package's public API.
library;

/// Parses an optional ISO-8601 timestamp.
DateTime? parseDateTime(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

/// Normalizes a `to`/`cc`/`bcc` value (a single address or a list of addresses)
/// into the comma-separated string the API expects.
String? joinAddresses(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  if (value is Iterable) return value.join(',');
  throw ArgumentError(
    'Address must be a String or an Iterable<String>, got ${value.runtimeType}',
  );
}

/// Returns a copy of [map] with all null-valued entries removed, so optional
/// fields are omitted from the request body.
Map<String, dynamic> compact(Map<String, dynamic> map) {
  map.removeWhere((_, value) => value == null);
  return map;
}

/// Decodes a JSON array into a list of [T] via [fromJson].
List<T> decodeList<T>(
  Object? value,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (value == null) return <T>[];
  return (value as List)
      .map((e) => fromJson(e as Map<String, dynamic>))
      .toList();
}
