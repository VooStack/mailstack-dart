import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Header name carrying the webhook signature.
const String webhookSignatureHeader = 'MailStack-Signature';

/// Verifies a `MailStack-Signature` header against the raw request body.
///
/// The signature is an HMAC-SHA256 over `"{timestamp}.{body}"`, compared in
/// constant time. Always pass the RAW body exactly as received — re-serializing
/// JSON changes the bytes and breaks the check.
///
/// [signature] is the header value, formatted `t=<unix-seconds>,v1=<hex>`.
/// [toleranceSeconds] rejects signatures older than the given window; pass `0`
/// to skip the freshness check (default 300 = 5 minutes).
///
/// ```dart
/// final ok = verifyWebhookSignature(
///   secret: Platform.environment['MAILSTACK_WEBHOOK_SECRET']!,
///   payload: rawBody,
///   signature: request.headers.value('mailstack-signature') ?? '',
/// );
/// ```
bool verifyWebhookSignature({
  required String secret,
  required String payload,
  required String signature,
  int toleranceSeconds = 300,
}) {
  if (secret.isEmpty || signature.isEmpty) return false;

  int? ts;
  String? v1;
  for (final part in signature.split(',')) {
    final i = part.indexOf('=');
    if (i <= 0) continue;
    final key = part.substring(0, i).trim();
    final value = part.substring(i + 1).trim();
    if (key == 't') {
      ts = int.tryParse(value);
    } else if (key == 'v1') {
      v1 = value;
    }
  }
  if (ts == null || v1 == null) return false;

  if (toleranceSeconds > 0) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if ((now - ts).abs() > toleranceSeconds) return false;
  }

  final mac = Hmac(sha256, utf8.encode(secret));
  final expected = mac.convert(utf8.encode('$ts.$payload')).toString();
  return _constantTimeEquals(expected, v1);
}

bool _constantTimeEquals(String a, String b) {
  if (a.length != b.length) return false;
  var result = 0;
  for (var i = 0; i < a.length; i++) {
    result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return result == 0;
}
