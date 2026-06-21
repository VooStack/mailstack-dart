# Changelog

## 0.1.0

- Initial release of the MailStack Dart SDK.
- `MailStackClient` with API-key and JWT + `X-MailStack-Org` auth.
- Resources: `emails` (send, sendBatch, bulk, lint, list, get, cancel),
  `messages` (list, get, events), `domains` (list, get, create, verify, delete,
  blocklist), `apiKeys` (list, create, delete), `templates` (list, get, create,
  update, delete, publish, preview), `webhooks` (list, get, create, update,
  delete, rotateSecret, deliveries, replay).
- `verifyWebhookSignature` helper (HMAC-SHA256, constant-time, 5-min tolerance).
- Integer-encoded enums: `MessageStatus`, `MessageEventType`,
  `SendingDomainStatus`, `TemplateStatus`.
