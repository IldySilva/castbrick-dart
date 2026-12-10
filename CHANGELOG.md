## 0.5.0

Additive release — no breaking changes.

### New Features
- **`live`** resource (`cb.live`) for live interactions (polls, votes, word
  clouds, audience Q&A, quizzes): `listSessions`, `createSession`,
  `getSession`, `updateSession`, `deleteSession`, `startSession`,
  `endSession`, `getResults`, `createActivity`, `updateActivity`,
  `deleteActivity`, `openActivity`, `closeActivity`, `approveResponse`,
  `rejectResponse`, `setWordHidden`.
- New models: `LiveSession`, `LiveSessionListItem`, `LiveActivity`,
  `LiveOption`, `LiveOptionInput`, `LiveSessionResults`,
  `LiveActivityResults`, `LiveOptionResult`, `LiveWordResult`,
  `LiveTextResult`, `LiveLeaderboardEntry` and `LiveActivityTypes` constants.
- Webhooks: new events `LiveSessionStarted`, `LiveSessionEnded` and
  `LiveActivityClosed` — constants in `LiveWebhookEvents` and payload models
  `LiveSessionStartedEvent`, `LiveSessionEndedEvent`, `LiveActivityClosedEvent`.

## 0.4.0

### New Features
- **`partner`** resource (`cb.partner`) for partner (reseller) accounts:
  `listClients`, `getClient`, `createClient`, `updateClient`, `deleteClient`,
  `suspendClient`, `resumeClient`, `allocate`, `createClientKey`,
  `revokeClientKey`, `enablePortal`, `disablePortal`, `getStatement`,
  `downloadStatement` (xlsx/html), `exportClients` (xlsx),
  `importClients` (CSV, multipart), `assignKey`, `assignSender`.
- New models: `PartnerClient`, `PartnerClientsReport`, `PartnerClientsTotals`,
  `PartnerClientDetail`, `PartnerClientKey`, `PartnerClientSender`,
  `PartnerClientMonth`, `PartnerClientAllocation`, `PartnerClientKeyCreated`,
  `PartnerClientImportResult`, `PartnerClientImportError`,
  `PartnerClientStatement`, `PartnerStatementDay`, `PartnerStatementSender`.
- Webhooks: new event `PartnerClientLimitReached` — constant
  `PartnerWebhookEvents.partnerClientLimitReached` and payload model
  `PartnerClientLimitReachedEvent`. (`Webhook.eventType` remains a `String`;
  no enum was changed.)
- **`SmsMessage.partnerClientId`** — new nullable field.
- **`sms.list()`** — new optional `partnerClientId` filter.

No breaking changes.

## 0.3.0

### New Features
- **`billing`** resource added for account balance, credit packages, and payment history.
- **`segments`** resource added for audience segmentation.
- **`templates`** resource added for managing message templates.
- **`webhooks`** resource added for webhook subscription management and logging.

## 0.2.0

### New Features
- **`push.issueToken()`** — issue short-lived HMAC-signed channel tokens for browser/mobile clients
- **`push.publish()`** — publish events to named channels from server-side code
- **`push.subscribe()`** — open SSE subscription; returns `PushSubscription` with per-channel `Stream<PushEvent>`
- New models: `PushEvent`, `PushTokenResponse`, `PushPublishResponse`
- `SseClient` — raw SSE stream parser over `http.Client.send()` (works on all Flutter platforms)
- Auto-reconnect with exponential backoff (1s → 30s), `Last-Event-ID` replay support

## 0.1.3

### Bug Fixes
- **`sms.cancelScheduled()`** — fixed endpoint from `POST /sms/cancel-scheduled` to `DELETE /sms/{id}` (was completely broken)
- **`contacts.createList()`** — now correctly returns `String` (the new list ID) instead of trying to deserialize a `ContactList` object
- **`contacts.create()`** — removed unsupported `emails` parameter; API only accepts `phoneNumbers`

### New Features
- **`sms.send()`** — added `fallback` parameter to control sender ID fallback behaviour
- **`sms.list()`** — added `status`, `phone`, `from` and `to` filter parameters
- **`CastBrickClient`** — corrected default `baseUrl` to `https://api.castbrick.co` (was incorrectly including `/v1` path prefix)

## 0.1.2

- Initial version.
