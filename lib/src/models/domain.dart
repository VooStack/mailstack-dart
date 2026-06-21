import '../json_utils.dart';
import 'enums.dart';

/// A DNS record to publish for a sending domain.
class DnsRecord {
  final String type;
  final String name;
  final String value;
  final int ttl;
  final String purpose;

  const DnsRecord({
    required this.type,
    required this.name,
    required this.value,
    required this.ttl,
    required this.purpose,
  });

  factory DnsRecord.fromJson(Map<String, dynamic> json) => DnsRecord(
        type: json['type'] as String,
        name: json['name'] as String,
        value: json['value'] as String,
        ttl: (json['ttl'] as num?)?.toInt() ?? 0,
        purpose: json['purpose'] as String? ?? '',
      );
}

/// A registered sending domain plus its DNS records and status.
class SendingDomain {
  final String id;
  final String domain;
  final SendingDomainStatus status;
  final String? customMailFromDomain;
  final DateTime? lastCheckedAt;
  final DateTime? verifiedAt;
  final DateTime createdAt;
  final List<DnsRecord> dnsRecords;

  const SendingDomain({
    required this.id,
    required this.domain,
    required this.status,
    required this.createdAt,
    required this.dnsRecords,
    this.customMailFromDomain,
    this.lastCheckedAt,
    this.verifiedAt,
  });

  factory SendingDomain.fromJson(Map<String, dynamic> json) => SendingDomain(
        id: json['id'] as String,
        domain: json['domain'] as String,
        status: SendingDomainStatus.fromInt(json['status'] as int),
        customMailFromDomain: json['customMailFromDomain'] as String?,
        lastCheckedAt: parseDateTime(json['lastCheckedAt']),
        verifiedAt: parseDateTime(json['verifiedAt']),
        createdAt: DateTime.parse(json['createdAt'] as String),
        dnsRecords: decodeList(json['dnsRecords'], DnsRecord.fromJson),
      );
}

/// Registers a new sending domain.
class CreateDomainRequest {
  final String domain;

  /// Optional MAIL FROM subdomain override.
  final String? mailFromSubdomain;

  const CreateDomainRequest({required this.domain, this.mailFromSubdomain});

  Map<String, dynamic> toJson() => compact({
        'domain': domain,
        'mailFromSubdomain': mailFromSubdomain,
      });
}

/// One blocklist's verdict for a domain.
class BlocklistListing {
  final String provider;
  final String zone;
  final bool listed;
  final List<String> codes;
  final String? error;

  const BlocklistListing({
    required this.provider,
    required this.zone,
    required this.listed,
    required this.codes,
    this.error,
  });

  factory BlocklistListing.fromJson(Map<String, dynamic> json) =>
      BlocklistListing(
        provider: json['provider'] as String,
        zone: json['zone'] as String,
        listed: json['listed'] as bool,
        codes: (json['codes'] as List?)?.cast<String>() ?? const [],
        error: json['error'] as String?,
      );
}

/// Aggregate blocklist check for a domain.
class BlocklistReport {
  final String domain;
  final bool anyListed;
  final List<BlocklistListing> lists;

  const BlocklistReport({
    required this.domain,
    required this.anyListed,
    required this.lists,
  });

  factory BlocklistReport.fromJson(Map<String, dynamic> json) =>
      BlocklistReport(
        domain: json['domain'] as String,
        anyListed: json['anyListed'] as bool,
        lists: decodeList(json['lists'], BlocklistListing.fromJson),
      );
}
