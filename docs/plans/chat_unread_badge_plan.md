# Chat unread badge plan

Date: 2026-12-21 · Branch: `feature/2026-12-21-chat-unread-count` · Status: Done

## Goal
The chat button on Active Ride and Ride Details shows how many messages from the rider the driver hasn't read yet (mirrored from the customer app).

## API
`GET /api/v1/chat/unreadCount?peerId=<riderId>` → `data.{ conversationId (null = no chat yet), unreadMessages }`. 400 `data.message` on a bad id. Without `peerId` unchanged (`unreadChats`). Count covers every trip with the same rider; deleted chats aren't counted.
- Reuse `ApiEndpoints.chatUnreadCount` (already `/api/v1`), new `peerId` query param.

## Structure
- `chat` data/domain: `PeerUnreadCount` entity + model (both fields), `getPeerUnreadCount(peerId)` through data source → repository → use case.
- `PeerUnreadCubit` (`HydratedCubit<PeerUnreadState>`, one cached record for the last peer, `follow(peerId)`): cached count first, one fetch when the screen opens (not on resume or reconnect).
- Live: MQTT `chat` frame or `newMessage` push from the rider → +1, de-duplicated by `messageId`; no API call. Opening the chat → 0 locally and counting paused until it closes (no refetch: MQTT `read` is processed async).
- UI: `AppCircleButton` gets an optional `badge` overlay (top-end), filled with `ChatUnreadBadge(compact: true)` (16 dp); inside `PeerChatButton` (owns its cubit; used by `rideContactActions`). Widget keys `rides_activeRide_chatUnreadBadge`, `rides_rideDetails_chatUnreadBadge`.

## Impact
- `AppCircleButton` badge option, `ChatUnreadBadge(compact: true)`, `AppSizes.countBadge`: same as the customer app.

## Open
- Badge look and position: no design, defaults to `ChatUnreadBadge` on the button's top-end corner.

## Test plan
Model parsing (null conversation, 0), cubit (+1, de-dupe, reset to 0, failure keeps the count), widget keys test.
