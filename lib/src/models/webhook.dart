import '../json_utils.dart';

/// An outbound webhook subscription (secret masked).
class Webhook {
  final String id;
  final String url;

  /// CSV of event-type names, or `*`.
  final String eventTypes;
  final bool enabled;
  final String secretHint;
  final DateTime? lastDeliveryAt;
  final int? lastStatusCode;
  final DateTime createdAt;

  const Webhook({
    required this.id,
    required this.url,
    required this.eventTypes,
    required this.enabled,
    required this.secretHint,
    required this.createdAt,
    this.lastDeliveryAt,
    this.lastStatusCode,
  });

  factory Webhook.fromJson(Map<String, dynamic> json) => Webhook(
        id: json['id'] as String,
        url: json['url'] as String,
        eventTypes: json['eventTypes'] as String,
        enabled: json['enabled'] as bool,
        secretHint: json['secretHint'] as String,
        lastDeliveryAt: parseDateTime(json['lastDeliveryAt']),
        lastStatusCode: (json['lastStatusCode'] as num?)?.toInt(),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Returned from create/rotate; [signingSecret] is shown exactly once.
class WebhookSecretResult {
  final Webhook webhook;

  /// Full `whsec_` signing secret — returned exactly once.
  final String signingSecret;

  const WebhookSecretResult({
    required this.webhook,
    required this.signingSecret,
  });

  factory WebhookSecretResult.fromJson(Map<String, dynamic> json) =>
      WebhookSecretResult(
        webhook: Webhook.fromJson(json['webhook'] as Map<String, dynamic>),
        signingSecret: json['signingSecret'] as String,
      );
}

/// Creates a webhook. [eventTypes] is a CSV of event-type names or a list;
/// null/empty defaults to all events.
class CreateWebhookRequest {
  final String url;
  final Object? eventTypes;
  final bool? enabled;

  const CreateWebhookRequest({
    required this.url,
    this.eventTypes,
    this.enabled,
  });

  Map<String, dynamic> toJson() => compact({
        'url': url,
        'eventTypes': _eventsToWire(eventTypes),
        'enabled': enabled,
      });
}

/// Updates a webhook's URL, subscribed events, and enabled flag.
class UpdateWebhookRequest {
  final String url;
  final Object? eventTypes;
  final bool? enabled;

  const UpdateWebhookRequest({
    required this.url,
    this.eventTypes,
    this.enabled,
  });

  Map<String, dynamic> toJson() => compact({
        'url': url,
        'eventTypes': _eventsToWire(eventTypes),
        'enabled': enabled,
      });
}

String? _eventsToWire(Object? events) {
  if (events == null) return null;
  if (events is String) return events;
  if (events is Iterable) return events.join(',');
  throw ArgumentError('eventTypes must be a String or Iterable<String>');
}

/// A single delivery attempt of an event to a webhook.
class WebhookDelivery {
  final String id;
  final String webhookId;
  final String messageEventId;
  final int? statusCode;
  final int attempt;
  final bool succeeded;
  final String? error;
  final DateTime createdAt;
  final DateTime? modifiedAt;

  const WebhookDelivery({
    required this.id,
    required this.webhookId,
    required this.messageEventId,
    required this.attempt,
    required this.succeeded,
    required this.createdAt,
    this.statusCode,
    this.error,
    this.modifiedAt,
  });

  factory WebhookDelivery.fromJson(Map<String, dynamic> json) =>
      WebhookDelivery(
        id: json['id'] as String,
        webhookId: json['webhookId'] as String,
        messageEventId: json['messageEventId'] as String,
        statusCode: (json['statusCode'] as num?)?.toInt(),
        attempt: json['attempt'] as int,
        succeeded: json['succeeded'] as bool,
        error: json['error'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        modifiedAt: parseDateTime(json['modifiedAt']),
      );
}
