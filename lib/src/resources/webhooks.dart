import '../client.dart';
import '../json_utils.dart';
import '../models/webhook.dart';

/// Outbound webhook management + replay (`/v1/webhooks`). Requires an
/// organization id. Verify incoming deliveries with `verifyWebhookSignature`.
class Webhooks {
  final MailStackClient _client;

  Webhooks(this._client);

  /// The org's webhooks (secrets masked).
  Future<List<Webhook>> list() async {
    final json = await _client.request('GET', '/v1/webhooks');
    return decodeList(json, Webhook.fromJson);
  }

  /// One webhook by id (secret masked).
  Future<Webhook> get(String id) async {
    final json =
        await _client.request('GET', '/v1/webhooks/${Uri.encodeComponent(id)}');
    return Webhook.fromJson(json as Map<String, dynamic>);
  }

  /// Creates a webhook. Returns the full signing secret exactly once.
  Future<WebhookSecretResult> create(CreateWebhookRequest request) async {
    final json =
        await _client.request('POST', '/v1/webhooks', body: request.toJson());
    return WebhookSecretResult.fromJson(json as Map<String, dynamic>);
  }

  /// Updates a webhook's URL, subscribed events, and enabled flag.
  Future<Webhook> update(String id, UpdateWebhookRequest request) async {
    final json = await _client.request(
        'PUT', '/v1/webhooks/${Uri.encodeComponent(id)}',
        body: request.toJson());
    return Webhook.fromJson(json as Map<String, dynamic>);
  }

  /// Soft-deletes a webhook.
  Future<void> delete(String id) async {
    await _client.request('DELETE', '/v1/webhooks/${Uri.encodeComponent(id)}');
  }

  /// Rotates the signing secret. Returns the new full secret exactly once.
  Future<WebhookSecretResult> rotateSecret(String id) async {
    final json = await _client.request(
        'POST', '/v1/webhooks/${Uri.encodeComponent(id)}/rotate-secret');
    return WebhookSecretResult.fromJson(json as Map<String, dynamic>);
  }

  /// Recent delivery attempts for a webhook (newest first). [limit] is clamped
  /// server-side (default 50).
  Future<List<WebhookDelivery>> deliveries(String id, {int? limit}) async {
    var path = '/v1/webhooks/${Uri.encodeComponent(id)}/deliveries';
    if (limit != null) path += '?limit=$limit';
    final json = await _client.request('GET', path);
    return decodeList(json, WebhookDelivery.fromJson);
  }

  /// Replays a delivery — re-enqueue the same (webhook, event).
  Future<WebhookDelivery> replay(String deliveryId) async {
    final json = await _client.request('POST',
        '/v1/webhooks/deliveries/${Uri.encodeComponent(deliveryId)}/replay');
    return WebhookDelivery.fromJson(json as Map<String, dynamic>);
  }
}
