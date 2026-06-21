import '../client.dart';
import '../json_utils.dart';
import '../models/domain.dart';

/// Sending-domain management (`/v1/domains`). Requires an organization id.
class Domains {
  final MailStackClient _client;

  Domains(this._client);

  /// The organization's sending domains.
  Future<List<SendingDomain>> list() async {
    final json = await _client.request('GET', '/v1/domains');
    return decodeList(json, SendingDomain.fromJson);
  }

  /// One sending domain, including DNS records + status.
  Future<SendingDomain> get(String id) async {
    final json =
        await _client.request('GET', '/v1/domains/${Uri.encodeComponent(id)}');
    return SendingDomain.fromJson(json as Map<String, dynamic>);
  }

  /// Registers a new sending domain; returns the DNS records to publish.
  Future<SendingDomain> create(CreateDomainRequest request) async {
    final json =
        await _client.request('POST', '/v1/domains', body: request.toJson());
    return SendingDomain.fromJson(json as Map<String, dynamic>);
  }

  /// Re-checks a domain's verification status with the provider.
  Future<SendingDomain> verify(String id) async {
    final json = await _client.request(
        'POST', '/v1/domains/${Uri.encodeComponent(id)}/verify');
    return SendingDomain.fromJson(json as Map<String, dynamic>);
  }

  /// Soft-deletes a sending domain.
  Future<void> delete(String id) async {
    await _client.request('DELETE', '/v1/domains/${Uri.encodeComponent(id)}');
  }

  /// Checks the domain against public blocklists (Spamhaus DBL / SURBL / URIBL).
  Future<BlocklistReport> blocklist(String id) async {
    final json = await _client.request(
        'GET', '/v1/domains/${Uri.encodeComponent(id)}/blocklist');
    return BlocklistReport.fromJson(json as Map<String, dynamic>);
  }
}
