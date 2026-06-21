import '../client.dart';
import '../json_utils.dart';
import '../models/email.dart';
import 'emails.dart' show listQuery;

/// Org-scoped reads over the message log (`/v1/messages`) — the Activity feed
/// and the Dev Inbox. Requires an organization id on the client.
class Messages {
  final MailStackClient _client;

  Messages(this._client);

  /// Recent messages (newest first). [test] filters live vs Dev Inbox (null for
  /// both); [limit] is clamped server-side (default 50).
  Future<List<Message>> list({bool? test, int? limit}) async {
    final json =
        await _client.request('GET', '/v1/messages${listQuery(test, limit)}');
    return decodeList(json, Message.fromJson);
  }

  /// One message with its rendered HTML/text bodies.
  Future<MessageDetail> get(String id) async {
    final json =
        await _client.request('GET', '/v1/messages/${Uri.encodeComponent(id)}');
    return MessageDetail.fromJson(json as Map<String, dynamic>);
  }

  /// A message's delivery timeline — the ordered provider events (sent,
  /// delivered, opened, clicked, bounced …) for end-to-end observability.
  Future<List<MessageEvent>> events(String id) async {
    final json = await _client.request(
        'GET', '/v1/messages/${Uri.encodeComponent(id)}/events');
    return decodeList(json, MessageEvent.fromJson);
  }
}
