import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:mailstack/mailstack.dart';
import 'package:test/test.dart';

const secret = 'whsec_test_secret';

String sign(String body, int ts, {String withSecret = secret}) {
  final mac = Hmac(sha256, utf8.encode(withSecret));
  final v1 = mac.convert(utf8.encode('$ts.$body')).toString();
  return 't=$ts,v1=$v1';
}

int nowSeconds() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

void main() {
  const body = '{"type":"Delivered"}';

  test('accepts a valid signature', () {
    final header = sign(body, nowSeconds());
    expect(
      verifyWebhookSignature(secret: secret, payload: body, signature: header),
      isTrue,
    );
  });

  test('rejects a tampered body', () {
    final header = sign(body, nowSeconds());
    expect(
      verifyWebhookSignature(
          secret: secret, payload: '{"type":"Bounce"}', signature: header),
      isFalse,
    );
  });

  test('rejects a wrong secret', () {
    final header = sign(body, nowSeconds());
    expect(
      verifyWebhookSignature(
          secret: 'whsec_other', payload: body, signature: header),
      isFalse,
    );
  });

  test('rejects an expired timestamp', () {
    final header = sign(body, nowSeconds() - 600);
    expect(
      verifyWebhookSignature(secret: secret, payload: body, signature: header),
      isFalse,
    );
  });

  test('zero tolerance skips the freshness check', () {
    final header = sign(body, nowSeconds() - 3600);
    expect(
      verifyWebhookSignature(
          secret: secret,
          payload: body,
          signature: header,
          toleranceSeconds: 0),
      isTrue,
    );
  });

  test('rejects a malformed or empty header', () {
    expect(
      verifyWebhookSignature(
          secret: secret, payload: body, signature: 'garbage'),
      isFalse,
    );
    expect(
      verifyWebhookSignature(secret: secret, payload: body, signature: ''),
      isFalse,
    );
  });
}
