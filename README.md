# Chat App (Flutter Client)

Flutter mobile client for the Laravel + Reverb chat backend.

This app uses:

- Riverpod for state management
- go_router for navigation
- Dio for API networking
- Sanctum bearer token auth
- Reverb (Pusher protocol) for realtime messaging

## Features

- Login and register
- Contacts and search
- One-to-one chat
- Send text and image messages
- Message pagination
- Delete message and delete conversation
- Seen receipts
- Realtime updates on both sides
- Active-chat fallback sync for websocket edge cases

## Backend Dependency

This app depends on the backend project in:

- `../Chat-application`

Required backend processes:

1. `php artisan serve`
2. `php artisan reverb:start`
3. `php artisan queue:listen`

## Environment Setup

Edit:

- `assets/env/env.dev`

Expected values for Android emulator:

```env
API_BASE_URL=http://10.0.2.2:8000/api
PUSHER_APP_KEY=YOUR_REVERB_APP_KEY
PUSHER_HOST=10.0.2.2
PUSHER_PORT=8080
PUSHER_SCHEME=http
PUSHER_CLUSTER=mt1
ATTACHMENT_BASE_URL=http://10.0.2.2:8000/storage/
```

Important:

- `PUSHER_APP_KEY` must match backend `REVERB_APP_KEY`.

## Install And Run

From `chat_app`:

```bash
flutter pub get
flutter run
```

If you use Android Studio emulator, select your AVD before run.

## Authentication Flow

1. User logs in via `/api/v1/auth/login`.
2. Token is stored in secure storage.
3. Dio interceptor attaches bearer token to protected API calls.
4. App startup validates token using `/api/v1/auth/me`.

## Chat Flow (High Level)

1. Open chat screen -> fetch page 1 messages.
2. Subscribe to `private-chatify.{myUserId}` realtime channel.
3. Send message -> API stores + backend broadcasts `messaging` event.
4. Incoming message appends instantly.
5. Receiver marks seen -> backend emits `seen` event.
6. Sender updates outgoing seen ticks.

Detailed flow document:

- `docs/CHAT_FLOW_DOCUMENTATION.md`

## Realtime Notes

To support both web Chatify and Flutter clients, backend broadcasts:

- `message` as HTML (for Chatify web)
- `message_data` as JSON (for Flutter)

Flutter listener reads `message_data` first.

If websocket callback is delayed on emulator/network conditions, active chat uses a 2-second `syncLatest()` fallback while screen is open.

## Project Structure

Key paths:

- `lib/core/network/api_client.dart`
- `lib/core/router/app_router.dart`
- `lib/features/auth/`
- `lib/features/contacts/`
- `lib/features/chat/`
- `docs/CHAT_FLOW_DOCUMENTATION.md`

## Troubleshooting

### Messages not realtime

1. Confirm backend Reverb process is running.
2. Confirm `PUSHER_APP_KEY` matches backend Reverb key.
3. Confirm emulator host uses `10.0.2.2`.
4. Confirm token is valid and private auth endpoint works.

### Emulator starts slowly or hangs

1. Cold boot AVD.
2. Delete snapshots.
3. Free disk space.

### Analyzer errors

Run:

```bash
dart analyze
```

## Test Users

Seed users from backend:

- `alice@example.com` / `password123`
- `bob@example.com` / `password123`
- `charlie@example.com` / `password123`

## Status

Implemented phases:

- Core app setup
- Auth
- Contacts + search
- Chat
- Realtime messaging + seen sync

Pending phases:

- Typing indicator
- Profile/settings
- Blocked users UI
