import '../json_utils.dart';
import 'enums.dart';

/// A single email to send. The [to], [cc], and [bcc] arguments accept either a
/// single address (`String`) or a list of addresses (`Iterable<String>`); the
/// SDK joins lists into the comma-separated string the API expects.
class SendEmailRequest {
  /// Sender address; its domain must be a Verified sending domain of your org.
  final String from;

  /// Optional sender display name.
  final String? fromName;

  /// Recipient address(es): `String` or `Iterable<String>`.
  final Object to;

  /// CC address(es): `String` or `Iterable<String>`.
  final Object? cc;

  /// BCC address(es): `String` or `Iterable<String>`.
  final Object? bcc;

  /// Reply-To address.
  final String? replyTo;

  final String subject;

  /// HTML body (provide [html] and/or [text], or a [templateId]).
  final String? html;

  /// Plain-text body.
  final String? text;

  /// Published template to render instead of inline bodies.
  final String? templateId;

  /// Variables for inline/template substitution.
  final Map<String, dynamic>? variables;

  /// Optional comma-separated tags.
  final String? tags;

  /// Optional future send time. When in the future, the message is held (status
  /// [MessageStatus.scheduled]) and dispatched then; cancel with
  /// `emails.cancel(id)`. Ignored by test-mode keys.
  final DateTime? sendAt;

  const SendEmailRequest({
    required this.from,
    required this.to,
    required this.subject,
    this.fromName,
    this.cc,
    this.bcc,
    this.replyTo,
    this.html,
    this.text,
    this.templateId,
    this.variables,
    this.tags,
    this.sendAt,
  });

  Map<String, dynamic> toJson() => compact({
        'from': from,
        'fromName': fromName,
        'to': joinAddresses(to),
        'cc': joinAddresses(cc),
        'bcc': joinAddresses(bcc),
        'replyTo': replyTo,
        'subject': subject,
        'html': html,
        'text': text,
        'templateId': templateId,
        'variables': variables,
        'tags': tags,
        'sendAt': sendAt?.toUtc().toIso8601String(),
      });
}

/// Response from accepting a single email (HTTP 202).
class SendEmailResponse {
  final String id;
  final String status;

  const SendEmailResponse({required this.id, required this.status});

  factory SendEmailResponse.fromJson(Map<String, dynamic> json) =>
      SendEmailResponse(
        id: json['id'] as String,
        status: json['status'] as String,
      );
}

/// Per-item result inside a batch/bulk send.
class BatchItemResult {
  final int index;
  final String? id;
  final String status;
  final String? error;

  const BatchItemResult({
    required this.index,
    required this.status,
    this.id,
    this.error,
  });

  factory BatchItemResult.fromJson(Map<String, dynamic> json) =>
      BatchItemResult(
        index: json['index'] as int,
        id: json['id'] as String?,
        status: json['status'] as String,
        error: json['error'] as String?,
      );
}

/// Response from a batch or bulk send.
class SendBatchResponse {
  final int accepted;
  final int rejected;
  final List<BatchItemResult> results;

  const SendBatchResponse({
    required this.accepted,
    required this.rejected,
    required this.results,
  });

  factory SendBatchResponse.fromJson(Map<String, dynamic> json) =>
      SendBatchResponse(
        accepted: json['accepted'] as int,
        rejected: json['rejected'] as int,
        results: decodeList(json['results'], BatchItemResult.fromJson),
      );
}

/// One target of a bulk send; its overrides win over the shared base.
class BulkRecipient {
  final String to;
  final String? subject;
  final String? cc;
  final String? bcc;
  final String? replyTo;
  final Map<String, dynamic>? variables;

  const BulkRecipient({
    required this.to,
    this.subject,
    this.cc,
    this.bcc,
    this.replyTo,
    this.variables,
  });

  Map<String, dynamic> toJson() => compact({
        'to': to,
        'subject': subject,
        'cc': cc,
        'bcc': bcc,
        'replyTo': replyTo,
        'variables': variables,
      });
}

/// Shared base message plus per-recipient overrides for `emails.bulk()`.
class BulkSendRequest {
  final String from;
  final String? fromName;
  final String? cc;
  final String? bcc;
  final String? replyTo;
  final String subject;
  final String? html;
  final String? text;
  final String? templateId;
  final Map<String, dynamic>? variables;
  final String? tags;
  final List<BulkRecipient> recipients;

  const BulkSendRequest({
    required this.from,
    required this.subject,
    required this.recipients,
    this.fromName,
    this.cc,
    this.bcc,
    this.replyTo,
    this.html,
    this.text,
    this.templateId,
    this.variables,
    this.tags,
  });

  Map<String, dynamic> toJson() => compact({
        'from': from,
        'fromName': fromName,
        'cc': cc,
        'bcc': bcc,
        'replyTo': replyTo,
        'subject': subject,
        'html': html,
        'text': text,
        'templateId': templateId,
        'variables': variables,
        'tags': tags,
        'recipients': recipients.map((r) => r.toJson()).toList(),
      });
}

/// A queued/sent message with its current status.
class Message {
  final String id;
  final String fromEmail;
  final String? fromName;
  final String toEmail;
  final String? cc;
  final String? bcc;
  final String? replyTo;
  final String subject;
  final MessageStatus status;
  final String? providerMessageId;
  final String? errorMessage;
  final String? tags;
  final DateTime queuedAt;
  final DateTime? sentAt;
  final DateTime createdAt;

  const Message({
    required this.id,
    required this.fromEmail,
    required this.toEmail,
    required this.subject,
    required this.status,
    required this.queuedAt,
    required this.createdAt,
    this.fromName,
    this.cc,
    this.bcc,
    this.replyTo,
    this.providerMessageId,
    this.errorMessage,
    this.tags,
    this.sentAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as String,
        fromEmail: json['fromEmail'] as String,
        fromName: json['fromName'] as String?,
        toEmail: json['toEmail'] as String,
        cc: json['cc'] as String?,
        bcc: json['bcc'] as String?,
        replyTo: json['replyTo'] as String?,
        subject: json['subject'] as String,
        status: MessageStatus.fromInt(json['status'] as int),
        providerMessageId: json['providerMessageId'] as String?,
        errorMessage: json['errorMessage'] as String?,
        tags: json['tags'] as String?,
        queuedAt: DateTime.parse(json['queuedAt'] as String),
        sentAt: parseDateTime(json['sentAt']),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// A message plus its rendered bodies (`messages.get()`).
class MessageDetail {
  final Message message;
  final String? htmlBody;
  final String? textBody;

  const MessageDetail({
    required this.message,
    this.htmlBody,
    this.textBody,
  });

  factory MessageDetail.fromJson(Map<String, dynamic> json) => MessageDetail(
        message: Message.fromJson(json['message'] as Map<String, dynamic>),
        htmlBody: json['htmlBody'] as String?,
        textBody: json['textBody'] as String?,
      );
}

/// One row of a message's delivery timeline (observability).
class MessageEvent {
  final String id;
  final MessageEventType type;
  final DateTime occurredAt;

  /// Parsed event metadata (clicked link, bounce subtype, UA/IP …), or null.
  final Map<String, dynamic>? metadata;

  const MessageEvent({
    required this.id,
    required this.type,
    required this.occurredAt,
    this.metadata,
  });

  factory MessageEvent.fromJson(Map<String, dynamic> json) => MessageEvent(
        id: json['id'] as String,
        type: MessageEventType.fromInt(json['type'] as int),
        occurredAt: DateTime.parse(json['occurredAt'] as String),
        metadata: json['metadata'] as Map<String, dynamic>?,
      );
}

/// A single finding from a pre-send lint.
class LintIssue {
  /// `error`, `warning`, or `info`.
  final String severity;

  /// Stable machine code, e.g. `BODY_NO_TEXT`.
  final String code;
  final String message;
  final String? fix;

  const LintIssue({
    required this.severity,
    required this.code,
    required this.message,
    this.fix,
  });

  factory LintIssue.fromJson(Map<String, dynamic> json) => LintIssue(
        severity: json['severity'] as String,
        code: json['code'] as String,
        message: json['message'] as String,
        fix: json['fix'] as String?,
      );
}

/// Authentication portion of a lint result.
class LintAuth {
  final String? domain;
  final bool domainVerified;
  final bool dkim;
  final bool alignedMailFrom;

  const LintAuth({
    required this.domainVerified,
    required this.dkim,
    required this.alignedMailFrom,
    this.domain,
  });

  factory LintAuth.fromJson(Map<String, dynamic> json) => LintAuth(
        domain: json['domain'] as String?,
        domainVerified: json['domainVerified'] as bool,
        dkim: json['dkim'] as bool,
        alignedMailFrom: json['alignedMailFrom'] as bool,
      );
}

/// Outcome of a pre-send lint (read-only, never billed).
class LintResult {
  /// 0–100 health score.
  final int score;

  /// `good`, `needs-work`, or `poor`.
  final String rating;

  /// True when there are no error-severity issues.
  final bool passed;
  final LintAuth authentication;
  final List<LintIssue> issues;

  const LintResult({
    required this.score,
    required this.rating,
    required this.passed,
    required this.authentication,
    required this.issues,
  });

  factory LintResult.fromJson(Map<String, dynamic> json) => LintResult(
        score: json['score'] as int,
        rating: json['rating'] as String,
        passed: json['passed'] as bool,
        authentication:
            LintAuth.fromJson(json['authentication'] as Map<String, dynamic>),
        issues: decodeList(json['issues'], LintIssue.fromJson),
      );
}
