import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mailstack/mailstack.dart';
import 'package:test/test.dart';

void main() {
  late http.Request captured;

  MailStackClient clientReturning(int status, String body, {String? orgId}) {
    final mock = MockClient((req) async {
      captured = req;
      return http.Response(body, status,
          headers: {'content-type': 'application/json'});
    });
    return MailStackClient(
      apiKey: 'ms_test_abc',
      organizationId: orgId,
      httpClient: mock,
    );
  }

  test('send sets method, path, auth header and JSON body', () async {
    final ms = clientReturning(202, '{"id":"msg_1","status":"queued"}');
    final res = await ms.emails.send(const SendEmailRequest(
      from: 'hello@yourdomain.com',
      to: 'user@example.com',
      subject: 'Welcome',
      html: '<h1>Hi</h1>',
    ));

    expect(res.id, 'msg_1');
    expect(res.status, 'queued');
    expect(captured.method, 'POST');
    expect(captured.url.path, '/v1/emails');
    expect(captured.headers['Authorization'], 'Bearer ms_test_abc');
    expect(captured.headers['Content-Type'], contains('application/json'));

    final sent = jsonDecode(captured.body) as Map<String, dynamic>;
    expect(sent['to'], 'user@example.com');
    expect(sent['subject'], 'Welcome');
    expect(sent.containsKey('cc'), isFalse, reason: 'empty cc must be omitted');
  });

  test('joins a list of recipients into a CSV string', () async {
    final ms = clientReturning(202, '{"id":"x","status":"queued"}');
    await ms.emails.send(const SendEmailRequest(
      from: 'a@b.com',
      to: ['a@example.com', 'b@example.com'],
      subject: 's',
      text: 't',
    ));
    final sent = jsonDecode(captured.body) as Map<String, dynamic>;
    expect(sent['to'], 'a@example.com,b@example.com');
  });

  test('omits X-MailStack-Org when no org id is configured', () async {
    final ms = clientReturning(202, '{"id":"x","status":"queued"}');
    await ms.emails.send(
        const SendEmailRequest(from: 'a@b.com', to: 'c@d.com', subject: 's'));
    expect(captured.headers.containsKey('X-MailStack-Org'), isFalse);
  });

  test('sends X-MailStack-Org when configured', () async {
    final ms = clientReturning(200, '[]', orgId: 'org_123');
    await ms.domains.list();
    expect(captured.headers['X-MailStack-Org'], 'org_123');
  });

  test('sendBatch wraps the emails envelope', () async {
    final ms = clientReturning(202, '{"accepted":1,"rejected":0,"results":[]}');
    final res = await ms.emails.sendBatch([
      const SendEmailRequest(from: 'a@b.com', to: 'c@d.com', subject: 's'),
    ]);
    expect(res.accepted, 1);
    expect(captured.url.path, '/v1/emails/batch');
    final sent = jsonDecode(captured.body) as Map<String, dynamic>;
    expect(sent['emails'], isA<List<dynamic>>());
  });

  test('list builds the test + limit query', () async {
    final ms = clientReturning(200, '[]', orgId: 'org_1');
    await ms.messages.list(test: true, limit: 25);
    expect(captured.url.path, '/v1/messages');
    expect(captured.url.queryParameters['test'], 'true');
    expect(captured.url.queryParameters['limit'], '25');
  });

  test('delete uses DELETE and sends no body', () async {
    final ms = clientReturning(200, '{"status":"ok"}', orgId: 'org_1');
    await ms.domains.delete('dom_1');
    expect(captured.method, 'DELETE');
    expect(captured.url.path, '/v1/domains/dom_1');
    expect(captured.body, isEmpty);
  });

  test('maps a non-2xx response to MailStackException', () async {
    final ms = clientReturning(422, '{"error":"validation failed"}');
    expect(
      () => ms.emails.send(
          const SendEmailRequest(from: 'a@b.com', to: 'c@d.com', subject: 's')),
      throwsA(isA<MailStackException>()
          .having((e) => e.statusCode, 'statusCode', 422)),
    );
  });

  test('parses integer-encoded enums on a message', () async {
    final ms = clientReturning(
      200,
      '{"id":"m1","fromEmail":"a@b.com","toEmail":"c@d.com","subject":"s",'
      '"status":3,"queuedAt":"2026-06-21T10:00:00Z","createdAt":"2026-06-21T10:00:00Z"}',
    );
    final msg = await ms.emails.get('m1');
    expect(msg.status, MessageStatus.delivered);
  });
}
