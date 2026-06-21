/// Enums mirroring the API's integer-encoded values.
///
/// The API serializes enums as integers (no string-enum converter). Each enum
/// exposes its raw wire [value] and a [fromInt] decoder.
library;

/// Lifecycle of an outbound message.
enum MessageStatus {
  queued(0),
  sending(1),
  sent(2),
  delivered(3),
  bounced(4),
  complained(5),
  failed(6),
  scheduled(7),
  canceled(8);

  const MessageStatus(this.value);

  /// Raw integer wire value.
  final int value;

  /// Decodes the integer wire value, defaulting to [MessageStatus.queued] for
  /// unrecognized values.
  static MessageStatus fromInt(int value) => MessageStatus.values.firstWhere(
        (e) => e.value == value,
        orElse: () => MessageStatus.queued,
      );
}

/// Provider event type in a message's delivery timeline.
enum MessageEventType {
  sent(0),
  delivered(1),
  bounce(2),
  complaint(3),
  open(4),
  click(5),
  reject(6),
  deliveryDelay(7);

  const MessageEventType(this.value);

  /// Raw integer wire value.
  final int value;

  /// Decodes the integer wire value, defaulting to [MessageEventType.sent] for
  /// unrecognized values.
  static MessageEventType fromInt(int value) =>
      MessageEventType.values.firstWhere(
        (e) => e.value == value,
        orElse: () => MessageEventType.sent,
      );
}

/// Verification lifecycle of a sending domain.
enum SendingDomainStatus {
  notStarted(0),
  pending(1),
  verified(2),
  failed(3);

  const SendingDomainStatus(this.value);

  /// Raw integer wire value.
  final int value;

  /// Decodes the integer wire value, defaulting to
  /// [SendingDomainStatus.notStarted] for unrecognized values.
  static SendingDomainStatus fromInt(int value) =>
      SendingDomainStatus.values.firstWhere(
        (e) => e.value == value,
        orElse: () => SendingDomainStatus.notStarted,
      );
}

/// Lifecycle state of an email template.
enum TemplateStatus {
  draft(0),
  published(1);

  const TemplateStatus(this.value);

  /// Raw integer wire value.
  final int value;

  /// Decodes the integer wire value, defaulting to [TemplateStatus.draft] for
  /// unrecognized values.
  static TemplateStatus fromInt(int value) => TemplateStatus.values.firstWhere(
        (e) => e.value == value,
        orElse: () => TemplateStatus.draft,
      );
}
