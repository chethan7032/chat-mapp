# Chat Flow Documentation

## Scope

This document explains the full chat flow across:

- Flutter mobile app (`chat_app`)
- Laravel API (`Chat-application`)
- Reverb WebSocket server (Pusher protocol)
- Chatify web client

It covers authentication, message lifecycle, realtime events, seen receipts, and fallback behavior.

## System Architecture

```text
Flutter App
  -> REST API (`/api/v1/*`) via Dio + Sanctum bearer token
  -> WebSocket (`private-chatify.{userId}`) via pusher_channels_flutter

Laravel Backend
  -> Auth + API endpoints (ChatApiController)
  -> DB writes (messages, seen state)
  -> Reverb broadcasts (`messaging`, `seen`)

Web Client (Chatify)
  -> Subscribes to same private channel
  -> Expects HTML message cards for instant append
```

## Environment Requirements

### Laravel `.env`

- `BROADCAST_CONNECTION=reverb`
- `REVERB_APP_ID`, `REVERB_APP_KEY`, `REVERB_APP_SECRET`
- `REVERB_HOST`, `REVERB_PORT=8080`, `REVERB_SCHEME=http`
- Pusher values aligned to Reverb values for local compatibility

### Flutter `assets/env/env.dev`

- `API_BASE_URL=http://10.0.2.2:8000/api`
- `PUSHER_APP_KEY=<same as REVERB_APP_KEY>`
- `PUSHER_HOST=10.0.2.2`
- `PUSHER_PORT=8080`
- `PUSHER_SCHEME=http`
- `PUSHER_CLUSTER=mt1`

## Core Components

### Flutter

- `lib/core/network/api_client.dart`
  - Dio client with auth interceptor.
- `lib/features/chat/presentation/providers/chat_provider.dart`
  - Chat state, pagination, send/delete/seen actions.
  - `syncLatest()` for active-screen fallback refresh.
- `lib/features/chat/data/realtime/chat_realtime_service.dart`
  - Channel subscription, pusher auth, event decode.
- `lib/features/chat/presentation/screens/chat_screen.dart`
  - UI lifecycle, realtime hookup, periodic sync.

### Laravel

- `app/Http/Controllers/Api/V1/ChatApiController.php`
  - `fetchMessages`, `sendMessage`, `markSeen`, `pusherAuth`.

## Data Contracts

### Fetch messages response (`GET /api/v1/chat/messages/{user}`)

```json
{
  "messages": [
    {
      "id": "uuid",
      "from_id": 1,
      "to_id": 2,
      "body": "hello",
      "attachment": { "new_name": "...", "old_name": "..." },
      "seen": false,
      "created_at": "2026-03-16T10:00:00.000000Z",
      "is_sender": true
    }
  ],
  "current_page": 1,
  "last_page": 1,
  "total": 1,
  "per_page": 30
}
```

### Send message response (`POST /api/v1/chat/messages`)

```json
{
  "message": {
    "id": "uuid",
    "from_id": 1,
    "to_id": 2,
    "body": "hello",
    "attachment": null,
    "seen": false,
    "created_at": "2026-03-16T10:00:00.000000Z"
  },
  "status": "sent"
}
```

### Realtime event payloads

#### `messaging` event

The backend now emits both formats:

- `message`: HTML string for Chatify web client.
- `message_data`: structured JSON for Flutter parsing.

Example:

```json
{
  "from_id": 1,
  "to_id": 2,
  "message": "<div class=\"message-card\">...</div>",
  "message_data": {
    "id": "uuid",
    "from_id": 1,
    "to_id": 2,
    "body": "hello",
    "attachment": null,
    "seen": false,
    "created_at": "2026-03-16T10:00:00.000000Z"
  }
}
```

#### `seen` event

```json
{
  "from_id": 2,
  "to_id": 1,
  "updated_count": 3
}
```

## Runtime Flows

### 1) App startup and auth

1. Flutter loads env.
2. `AuthController.initialize()` checks token from secure storage.
3. If token exists, `GET /api/v1/auth/me` validates session.
4. Router redirects to login or home.

### 2) Open chat

1. User enters chat screen.
2. `loadMessages()` fetches first page.
3. `markSeen()` marks unread incoming messages.
4. Realtime service subscribes to `private-chatify.{myUserId}`.
5. Auto-sync timer starts (2 seconds).

### 3) Send message from Flutter

1. UI submits text/file.
2. `POST /api/v1/chat/messages` stores message.
3. UI appends sent message from API response.
4. Backend emits `messaging` to receiver channel.
5. Receiver updates instantly via realtime listener.

### 4) Receive message on Flutter

1. Realtime listener gets `messaging`.
2. If `message_data` exists, parse and append immediately.
3. If only HTML message exists, trigger fallback reload (`loadMessages()`).
4. Screen auto-scrolls to bottom.
5. Receiver calls `markSeen()`.

### 5) Seen receipt flow

1. Receiver calls `POST /api/v1/chat/messages/{user}/seen`.
2. Backend updates rows (`seen=false -> true`).
3. Backend emits `seen` to sender channel.
4. Sender marks outgoing bubbles as seen (double tick update).

## Why web-to-mobile delay happened (and fix)

### Root cause

Chatify web expects `messaging.message` as HTML. Earlier API payload sent object JSON in `message`, so web append logic was incompatible.

### Fix applied

- Backend emits:
  - `message` as HTML for web.
  - `message_data` as JSON for Flutter.
- Flutter listener updated to parse `message_data` first.
- Added active-chat `syncLatest()` timer fallback for reliability on emulator/network edge cases.

## Polling Fallback Design

`syncLatest()` runs every 2 seconds only while chat screen is open.

- No blocking loader.
- Updates state only if list changed.
- Calls `markSeen()` when unread incoming messages are detected.

This provides near-realtime reliability if websocket callbacks are delayed.

## Operational Checklist

Keep these processes running:

1. `php artisan serve`
2. `php artisan reverb:start`
3. `php artisan queue:listen`

If any process stops, realtime behavior may degrade.

## Debug Checklist

If realtime fails:

1. Verify `PUSHER_APP_KEY` in Flutter equals backend Reverb key.
2. Verify emulator host uses `10.0.2.2`.
3. Confirm private auth endpoint returns `auth` signature.
4. Confirm channel name is `private-chatify.{myUserId}`.
5. Check Reverb terminal logs while sending message.
6. Verify bearer token attached to `/api/v1/pusher/auth`.

## Current Status

- Mobile -> Web: realtime working
- Web -> Mobile: realtime working
- Seen updates: realtime working
- Active chat fallback sync: enabled
