# DM Companion

A private, offline-capable Flutter client for reading and replying to your
own Instagram direct messages — nothing else. No Discover tab, no Reels
tab, no browsing other people's profiles. A shared post/reel only opens
the single item that was shared, never the sender's feed.

## Why the network layer is mocked

There is no public Instagram API that lets a personal account log in and
access its own full DM inbox the way the official app does. The only
legitimate option is Meta's **Instagram Messaging API** (via the Graph
API), which:

- requires the account to be converted to a **Business or Creator**
  account and linked to a Facebook Page,
- requires a Meta Developer App with Instagram Business Login and App
  Review approval for `instagram_manage_messages`,
- only exposes conversations where the other person messaged first, and
- only allows free-form sends within 24h of their last message (reading
  history is not time-limited — see `ApiEndpoints` doc comment).

This app is built end-to-end against that contract (`DioClient`,
`ApiEndpoints`, error mapping for 401/403/429) but ships with
`MockAuthRemoteDataSource` / `MockConversationRemoteDataSource` standing
in for the real backend, including a simulated incoming-message stream so
the notification and offline-cache paths are fully exercised. Swapping in
a real implementation only touches the two data source registrations in
`lib/core/di/injection_container.dart` — nothing in the domain or
presentation layers needs to change.

## Architecture

Clean Architecture, feature-first:

```
lib/
  core/            # DI, networking, error types, notifications, constants
  features/
    auth/          # OAuth login, session storage
    conversations/ # inbox, chat, offline cache, real-time updates
    media_viewer/  # single-item viewer for shared posts/reels
```

Each feature has `domain` (entities, repository interfaces, use cases),
`data` (models, remote/local data sources, repository implementations),
and `presentation` (BLoC, pages, widgets). State management is
`flutter_bloc`; networking is `dio`; errors are `Either<Failure, T>` via
`dartz` so the UI never sees a raw exception.

## Key behaviors

- **Offline-first inbox**: every successful sync writes to a local
  SQLite cache (`sqflite`); conversations and messages are served from
  cache when there's no connectivity, so the app is useful even when the
  Instagram app itself isn't installed or reachable.
- **Notifications**: a new message shown while the app process is alive
  raises a local notification (skipped for whichever chat is currently
  open) and deep-links back into that conversation on tap. Reliable
  delivery while the app is fully killed needs a push channel (Firebase
  Cloud Messaging fed by the Graph API webhook) — the integration point
  is documented in `NotificationService.initialize`.
- **Session handling**: a 401 from the API funnels through
  `SessionExpiryNotifier` to force the user back to the login screen and
  clear the stored token.
- **Optimistic sends**: `ChatBloc` shows a message immediately with a
  "sending" state, then reconciles it with the real send result,
  including a tap-to-retry affordance on failure.

## Running

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Tests

- `test/features/auth/presentation/bloc/auth_bloc_test.dart` — login,
  session restore, and forced-logout-on-expiry flows.
- `test/features/conversations/presentation/bloc/chat_bloc_test.dart` —
  optimistic send, success, and failure/retry.
- `test/features/conversations/data/models/message_model_test.dart` —
  cache (de)serialization round trips, including shared media.
- `test/core/network/dio_client_test.dart` — HTTP status → domain
  exception mapping.
