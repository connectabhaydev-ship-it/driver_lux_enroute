# Chat plan

Date: 2026-12-09 · Branch: `feature/2026-12-09-active-ride` · Status: Done

## Goal
Driver and rider chat during a ride (Chat design: thread + "No Conversations Yet!"), opened from Active Ride.

## Shared with the customer app
- App-agnostic: `core/services/realtime_service/` (MQTT transport) and `features/chat/` copy unchanged; only `ChatConfig` in `inject_chat.dart` differs (customer-fixes #25).

## API
- History: `GET /api/chat/individual?userId=&offset=&limit=` (offset 0 = newest page, oldest first; marks received read).
- Live (MQTT, backend MQTT guide): `lux/{env}/connection/chat/{sorted ids}` for `chat`, `delivered`, `read` / `isSeen`, `isOnline` / `isOffline`; `lux/{env}/status/chat` on foreground / background.
- Doc gaps: no response examples (`currentUser` read leniently); broker values per flavor still to come from the backend team.

## Built without a design (2026-12-09)
- Messages (`/chats`, `ConversationsScreen`): `GET /api/chat/summary` paged + name search (`text`), long-press → delete (`DELETE /api/chat/{conversationId}`). Opened from a Settings "Messages" row with the unread count (`GET /api/chat/unreadCount`).
- Images: attach (camera / gallery, crop) → `image-upload-sync` → `chat` event `type: image`, `additionalData: [{ url, width, height }]`.
- `newMessage` push tap → that chat (`/chat?peerId=&name=`); no Android banner while that chat is open.

## Open
- Full-screen image viewer (`TODO(chat)`); a nav-bar badge; the API doc lists `unreadCount` / delete as `user` access (the backend guide says both roles).
