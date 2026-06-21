import '../client.dart';
import '../json_utils.dart';
import '../models/api_key.dart';

/// API-key management (`/v1/api-keys`). Requires an organization id.
class ApiKeys {
  final MailStackClient _client;

  ApiKeys(this._client);

  /// The organization's API keys (never returns secrets).
  Future<List<ApiKey>> list() async {
    final json = await _client.request('GET', '/v1/api-keys');
    return decodeList(json, ApiKey.fromJson);
  }

  /// Creates an API key. The returned [ApiKeyCreationResult.fullKey] is shown
  /// exactly once.
  Future<ApiKeyCreationResult> create(CreateApiKeyRequest request) async {
    final json =
        await _client.request('POST', '/v1/api-keys', body: request.toJson());
    return ApiKeyCreationResult.fromJson(json as Map<String, dynamic>);
  }

  /// Revokes an API key.
  Future<void> delete(String id) async {
    await _client.request('DELETE', '/v1/api-keys/${Uri.encodeComponent(id)}');
  }
}
