import 'dart:convert';

import 'package:http/http.dart' as http;

import 'exception.dart';
import 'resources/api_keys.dart';
import 'resources/domains.dart';
import 'resources/emails.dart';
import 'resources/messages.dart';
import 'resources/templates.dart';
import 'resources/webhooks.dart';

/// Production MailStack API base URL.
const String defaultBaseUrl = 'https://api.mailstack.voostack.com';

/// The MailStack API client.
///
/// The send API ([emails]) is authorized with an API key. The dashboard-scoped
/// resources ([domains], [apiKeys], [templates], [messages], [webhooks]) are
/// authorized with a user JWT and require an [organizationId], sent as the
/// `X-MailStack-Org` header.
///
/// ```dart
/// final ms = MailStackClient(apiKey: 'ms_live_...');
/// final res = await ms.emails.send(SendEmailRequest(
///   from: 'hello@yourdomain.com',
///   to: 'user@example.com',
///   subject: 'Welcome',
///   html: '<h1>Hi!</h1>',
/// ));
/// ms.close();
/// ```
///
/// > This SDK is intended for server/backend Dart. Do not embed an `ms_live_`
/// > key in a shipped Flutter app — proxy sends through your own backend.
class MailStackClient {
  /// The API key sent as a Bearer token on every request.
  final String apiKey;

  /// The resolved base URL (trailing slashes stripped).
  final String baseUrl;

  /// Organization id (VooStackOrganizationId) sent as `X-MailStack-Org`.
  final String? organizationId;

  final http.Client _http;
  final bool _ownsHttp;

  /// Operations on the send API (`/v1/emails`).
  late final Emails emails;

  /// Message log: Activity feed + Dev Inbox (`/v1/messages`).
  late final Messages messages;

  /// Sending-domain management (`/v1/domains`).
  late final Domains domains;

  /// API-key management (`/v1/api-keys`).
  late final ApiKeys apiKeys;

  /// Email-template management (`/v1/templates`).
  late final Templates templates;

  /// Outbound webhook management + replay (`/v1/webhooks`).
  late final Webhooks webhooks;

  MailStackClient({
    required this.apiKey,
    String? baseUrl,
    this.organizationId,
    http.Client? httpClient,
  })  : baseUrl = (baseUrl ?? defaultBaseUrl).replaceAll(RegExp(r'/+$'), ''),
        _http = httpClient ?? http.Client(),
        _ownsHttp = httpClient == null {
    if (apiKey.isEmpty) {
      throw ArgumentError('A MailStack API key is required.');
    }
    emails = Emails(this);
    messages = Messages(this);
    domains = Domains(this);
    apiKeys = ApiKeys(this);
    templates = Templates(this);
    webhooks = Webhooks(this);
  }

  /// Closes the underlying HTTP client if this instance created it. No-op when a
  /// custom [http.Client] was supplied (you own its lifecycle).
  void close() {
    if (_ownsHttp) _http.close();
  }

  /// Issues a request and returns the decoded JSON body (or null for an empty
  /// response). Throws [MailStackException] on any non-2xx status.
  ///
  /// Intended for internal use by the resource classes.
  Future<dynamic> request(String method, String path, {Object? body}) async {
    final hasBody = body != null;
    final req = http.Request(method, Uri.parse('$baseUrl$path'));
    req.headers['Authorization'] = 'Bearer $apiKey';
    req.headers['Accept'] = 'application/json';
    if (organizationId != null) {
      req.headers['X-MailStack-Org'] = organizationId!;
    }
    if (hasBody) {
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode(body);
    }

    final response = await http.Response.fromStream(await _http.send(req));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MailStackException(response.statusCode, response.body);
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }
}
