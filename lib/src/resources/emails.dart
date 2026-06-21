import '../client.dart';
import '../json_utils.dart';
import '../models/email.dart';

/// Operations on the send API (`/v1/emails`). Authorized with an API key.
class Emails {
  final MailStackClient _client;

  Emails(this._client);

  /// Queues a single email. Resolves with the message id + status (HTTP 202).
  Future<SendEmailResponse> send(SendEmailRequest request) async {
    final json =
        await _client.request('POST', '/v1/emails', body: request.toJson());
    return SendEmailResponse.fromJson(json as Map<String, dynamic>);
  }

  /// Queues a batch of fully-specified emails (max 100). Per-item results.
  Future<SendBatchResponse> sendBatch(List<SendEmailRequest> emails) async {
    final json = await _client.request('POST', '/v1/emails/batch',
        body: {'emails': emails.map((e) => e.toJson()).toList()});
    return SendBatchResponse.fromJson(json as Map<String, dynamic>);
  }

  /// Personalized bulk send: one shared base message + a recipients list with
  /// per-recipient overrides (max 100).
  Future<SendBatchResponse> bulk(BulkSendRequest request) async {
    final json = await _client.request('POST', '/v1/emails/bulk',
        body: request.toJson());
    return SendBatchResponse.fromJson(json as Map<String, dynamic>);
  }

  /// Read-only pre-send deliverability + content health check. Nothing is
  /// queued or billed.
  Future<LintResult> lint(SendEmailRequest request) async {
    final json = await _client.request('POST', '/v1/emails/lint',
        body: request.toJson());
    return LintResult.fromJson(json as Map<String, dynamic>);
  }

  /// Recent messages (newest first). [test] filters live vs Dev Inbox (null for
  /// both); [limit] is clamped server-side (default 50).
  Future<List<Message>> list({bool? test, int? limit}) async {
    final json =
        await _client.request('GET', '/v1/emails${listQuery(test, limit)}');
    return decodeList(json, Message.fromJson);
  }

  /// A message and its current status by id.
  Future<Message> get(String id) async {
    final json =
        await _client.request('GET', '/v1/emails/${Uri.encodeComponent(id)}');
    return Message.fromJson(json as Map<String, dynamic>);
  }

  /// Cancels a future-dated (scheduled) message before it dispatches.
  Future<Message> cancel(String id) async {
    final json = await _client.request(
        'POST', '/v1/emails/${Uri.encodeComponent(id)}/cancel');
    return Message.fromJson(json as Map<String, dynamic>);
  }
}

/// Builds the shared `?test=&limit=` query for the message-list endpoints.
String listQuery(bool? test, int? limit) {
  final params = <String, String>{};
  if (test != null) params['test'] = test.toString();
  if (limit != null) params['limit'] = limit.toString();
  if (params.isEmpty) return '';
  return '?${Uri(queryParameters: params).query}';
}
