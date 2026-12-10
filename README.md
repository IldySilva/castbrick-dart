# castbrick

Official Dart SDK for the [CastBrick](https://castbrick.co) API — send SMS, manage contacts and run broadcasts from any Dart or Flutter app.

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  castbrick: ^0.2.0
```

Then run:

```bash
dart pub get
```

## Quick start

```dart
import 'package:castbrick/castbrick.dart';

final cb = CastBrick(apiKey: 'your_api_key_here');

// Send an SMS
final result = await cb.sms.send(
  to: ['+244923000000'],
  content: 'Hello from CastBrick!',
);
print(result.status);

cb.close();
```

## SMS

```dart
// Send
await cb.sms.send(
  to: ['+244923000000', '+244912000000'],
  content: 'Your OTP is 1234',
  senderId: 'MyApp',                                     // optional
  scheduledAt: DateTime.now().add(const Duration(hours: 1)), // optional
  fallback: true,                                        // optional
);

// List (with optional filters)
final page = await cb.sms.list(
  page: 1,
  pageSize: 20,
  status: 'delivered',       // pending | sent | delivered | failed | scheduled
  phone: '+244923000000',
  from: DateTime(2026, 1, 1),
  to: DateTime(2026, 6, 1),
  partnerClientId: 'client-id', // partner accounts: only this client's messages
);
print('${page.totalCount} messages');
// Partner accounts: each SmsMessage has a nullable `partnerClientId`.

// Cancel a scheduled SMS
await cb.sms.cancelScheduled('message-id');
```

## Contacts

```dart
// List (with optional search)
final page = await cb.contacts.list(search: 'john');

// Get
final contact = await cb.contacts.get('contact-id');

// Create — comma or newline-separated phone numbers
await cb.contacts.create(phoneNumbers: '+244923000000,+244912000000');

// Delete
await cb.contacts.delete('contact-id');
```

### Contact lists

```dart
// List all
final lists = await cb.contacts.listLists();

// Create — returns the new list ID (String)
final listId = await cb.contacts.createList('VIP Customers');

// Add / remove a contact
await cb.contacts.addToList(listId, contact.id);
await cb.contacts.removeFromList(listId, contact.id);
```

## Broadcasts

```dart
// Create
final id = await cb.broadcasts.create(
  name: 'Black Friday',
  message: '50% off everything today!',
  contactListId: 'list-id', // optional
  senderId: 'MyApp',        // optional
);

// Send immediately
await cb.broadcasts.send(id);

// Update (supports scheduling)
await cb.broadcasts.update(
  id,
  name: 'Black Friday',
  message: '50% off everything today!',
  scheduleAt: DateTime(2026, 11, 28, 9, 0),
);

// Other operations
await cb.broadcasts.cancel(id);
final newId = await cb.broadcasts.duplicate(id);
await cb.broadcasts.delete(id);

// List / get
final page = await cb.broadcasts.list();
final broadcast = await cb.broadcasts.get(id);
print(broadcast.status);
```

## Push (Realtime pub/sub)

CastBrick Push lets you deliver realtime events to Flutter/Dart clients via SSE channels.

### Server-side: issue token + publish

```dart
// Issue a short-lived channel token for the client
final tokenResponse = await cb.push.issueToken(
  channels: ['orders', 'user-42'],
  userId: 'user-123',  // optional
  ttlSeconds: 3600,    // optional, default 3600
);

// Publish an event to a channel
final result = await cb.push.publish(
  channel: 'orders',
  event: 'order.created',
  data: {'orderId': 'abc123', 'total': 5000},
);

print('${result.delivered} delivered, ${result.creditsUsed} credits');
```

### Client-side: subscribe to channels

```dart
// token comes from your backend (via issueToken above)
final subscription = cb.push.subscribe(token: tokenResponse.token);

// Listen to events on a specific channel
subscription.on('orders').listen((PushEvent event) {
  print('${event.event}: ${event.data}');
});

// Listen to another channel on the same connection
subscription.on('user-42').listen((PushEvent event) {
  print(event.data);
});

// Close when done
subscription.dispose();
```

The subscription auto-reconnects on network loss with exponential backoff (1s → 30s) and replays missed events using `Last-Event-ID`.

## Billing

```dart
// Get current credit balance
final balance = await cb.billing.getBalance();

// List available credit packages
final packages = await cb.billing.listPackages();

// List credit consumption/transaction history
final history = await cb.billing.listTransactions();
```

## Segments, Templates & Webhooks

The SDK also provides native access to `cb.segments`, `cb.templates`, and `cb.webhooks`.

```dart
// Example: Create a Webhook
await cb.webhooks.create(
  url: 'https://yourapp.com/webhooks/castbrick',
  events: ['sms.delivered', 'sms.failed'],
);
```

## Partner accounts (resellers)

If your account is a partner, `cb.partner` manages your end clients: monthly
limits, allocated SMS, client API keys, senders, a read-only portal link and
monthly statements. With an API key, use a **Full**, non-sandbox key that is
**not** linked to a client (otherwise `403 Partner.ApiKeyNotAllowed`).

```dart
// Report for the period (default: current month)
final report = await cb.partner.listClients(search: 'Loja');
for (final c in report.items) {
  print('${c.name}: ${c.usedThisMonth}/${c.monthlySmsLimit ?? '∞'}');
}

// Create / read / update / delete
final id = await cb.partner.createClient(
  name: 'Loja Kilamba',
  contactEmail: 'ana@loja.ao',
  monthlySmsLimit: 1000,      // null = no limit
  resalePricePerSms: 12.5,    // optional
  usesAllocation: true,       // optional: prepaid SMS balance per client
);
final detail = await cb.partner.getClient(id, months: 6);
// updateClient replaces name/contacts/notes/limit; price/flags keep when null
await cb.partner.updateClient(id, name: 'Loja Kilamba', monthlySmsLimit: 2000);
await cb.partner.deleteClient(id);

// Pause / resume all sends
await cb.partner.suspendClient(id, reason: 'Pagamento em atraso');
await cb.partner.resumeClient(id);

// Allocated SMS: positive gives, negative removes → returns the new balance
final balance = await cb.partner.allocate(id, amount: 500, note: 'Pack Dez');

// SMS-only key for the client (the full key is only shown once)
final key = await cb.partner.createClientKey(id, name: 'POS');
await cb.partner.revokeClientKey(id, key.id);

// Link existing keys / senders to a client (null unlinks)
await cb.partner.assignKey('key-id', id);
await cb.partner.assignSender('sender-id', null);

// Read-only portal for the end client
final token = await cb.partner.enablePortal(id); // /public/partner-portal/{token}
await cb.partner.disablePortal(id);

// Monthly statement
final st = await cb.partner.getStatement(id, period: '2026-11');
print('${st.billable} SMS · ${st.resaleAmountKz ?? '-'} Kz');
final xlsx = await cb.partner.downloadStatement(id, period: '2026-11');
final html = await cb.partner.downloadStatement(id, format: 'html');

// Excel export of the clients report
final file = await cb.partner.exportClients();

// Bulk import from CSV (header: name;email;phone;limit;notes — , or ;)
final res = await cb.partner.importClients(utf8.encode(csvString));
print('${res.created} created, ${res.skipped} skipped, ${res.errors.length} errors');
```

Sends and verification codes from a client's key count toward its limit and
may fail with `PartnerClient.Suspended`, `PartnerClient.MonthlyLimitReached`
or `PartnerClient.InsufficientBalance`.

### Partner webhooks

SMS webhook payloads include `partnerClientId` only when the message belongs to
a partner client. The `PartnerClientLimitReached` event
(`PartnerWebhookEvents.partnerClientLimitReached`) can be parsed with:

```dart
final event = PartnerClientLimitReachedEvent.fromJson(payload);
if (event.isAllocationExhausted) { /* top up */ }
```

## Live interactions

`cb.live` runs live polls, votes, word clouds, audience Q&A and quizzes.
Participants answer on the web (link or QR code) at `https://castbrick.co/e/{code}`;
the presenter screen is `https://castbrick.co/present/{presenterToken}` — treat
the presenter token like a secret. Requires an API key with full permission
(SMS-only keys get `403`).

```dart
final sessionId = await cb.live.createSession(title: 'Town hall');
final session = await cb.live.getSession(sessionId); // code, presenterToken, activities
final page = await cb.live.listSessions(page: 1, pageSize: 20, search: 'town');

final pollId = await cb.live.createActivity(
  sessionId,
  type: LiveActivityTypes.poll,
  title: 'Which topic next?',
  options: const [LiveOptionInput('Pricing'), LiveOptionInput('Roadmap'), LiveOptionInput('Hiring')],
  allowMultiple: true,
  maxChoices: 2,
);
final quizId = await cb.live.createActivity(
  sessionId,
  type: LiveActivityTypes.quiz,
  title: 'Capital of Angola?',
  options: const [LiveOptionInput('Luanda', isCorrect: true), LiveOptionInput('Benguela')],
);

await cb.live.startSession(sessionId);
await cb.live.openActivity(pollId); // one open activity at a time
await cb.live.closeActivity(pollId);

final results = await cb.live.getResults(sessionId); // options, words, texts, leaderboard

// Moderation
await cb.live.approveResponse(responseId);          // Q&A question → shown on screen
await cb.live.rejectResponse(responseId);
await cb.live.setWordHidden(cloudId, 'spam');       // hide: false shows it again

await cb.live.endSession(sessionId); // closes the open activity; cannot be undone
```

Webhook events `LiveWebhookEvents.liveSessionStarted`, `liveActivityClosed` and
`liveSessionEnded` carry the session and its results (never one per vote); parse
`data` with `LiveSessionStartedEvent`, `LiveActivityClosedEvent` and
`LiveSessionEndedEvent`.

---

## Error handling

All API errors throw a `CastBrickApiError`:

```dart
try {
  await cb.sms.send(to: ['+244923000000'], content: 'Hello!');
} on CastBrickApiError catch (e) {
  print('${e.status}: ${e.body}');
  // 401 → invalid or revoked API key
  // 402 → insufficient credits
  // 422 → validation error
}
```

## License

MIT
