import '../json_utils.dart';

/// Describes an API key (secrets are never returned).
class ApiKey {
  final String id;
  final String name;
  final String keyPrefix;
  final String maskedKey;
  final List<String> scopes;
  final DateTime? lastUsedAt;
  final DateTime? expiresAt;
  final DateTime? revokedAt;
  final bool isActive;
  final DateTime createdAt;

  const ApiKey({
    required this.id,
    required this.name,
    required this.keyPrefix,
    required this.maskedKey,
    required this.scopes,
    required this.isActive,
    required this.createdAt,
    this.lastUsedAt,
    this.expiresAt,
    this.revokedAt,
  });

  factory ApiKey.fromJson(Map<String, dynamic> json) => ApiKey(
        id: json['id'] as String,
        name: json['name'] as String,
        keyPrefix: json['keyPrefix'] as String,
        maskedKey: json['maskedKey'] as String,
        scopes: (json['scopes'] as List?)?.cast<String>() ?? const [],
        lastUsedAt: parseDateTime(json['lastUsedAt']),
        expiresAt: parseDateTime(json['expiresAt']),
        revokedAt: parseDateTime(json['revokedAt']),
        isActive: json['isActive'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Creates an API key. Scopes are wire strings such as `emails:send`,
/// `domains:read`, `templates:read`, `templates:write`.
class CreateApiKeyRequest {
  final String name;
  final List<String> scopes;
  final DateTime? expiresAt;

  const CreateApiKeyRequest({
    required this.name,
    required this.scopes,
    this.expiresAt,
  });

  Map<String, dynamic> toJson() => compact({
        'name': name,
        'scopes': scopes,
        'expiresAt': expiresAt?.toUtc().toIso8601String(),
      });
}

/// Result of creating an API key. [fullKey] is returned exactly once.
class ApiKeyCreationResult {
  final ApiKey key;

  /// The full API key — shown exactly once. Store it securely.
  final String fullKey;

  const ApiKeyCreationResult({required this.key, required this.fullKey});

  factory ApiKeyCreationResult.fromJson(Map<String, dynamic> json) =>
      ApiKeyCreationResult(
        key: ApiKey.fromJson(json['key'] as Map<String, dynamic>),
        fullKey: json['fullKey'] as String,
      );
}
