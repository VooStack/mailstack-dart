/// The official Dart SDK for the [MailStack](https://mailstack.voostack.com)
/// email API — send transactional email, manage sending domains and templates,
/// stream delivery events, and verify webhooks.
///
/// Intended for server/backend Dart. Do not embed an `ms_live_` key in a
/// shipped Flutter app — proxy sends through your own backend.
library;

export 'src/client.dart' show MailStackClient, defaultBaseUrl;
export 'src/exception.dart';
export 'src/webhook.dart';

export 'src/models/enums.dart';
export 'src/models/email.dart';
export 'src/models/domain.dart';
export 'src/models/api_key.dart';
export 'src/models/template.dart';
export 'src/models/webhook.dart';

export 'src/resources/emails.dart' show Emails;
export 'src/resources/messages.dart';
export 'src/resources/domains.dart';
export 'src/resources/api_keys.dart';
export 'src/resources/templates.dart';
export 'src/resources/webhooks.dart';
