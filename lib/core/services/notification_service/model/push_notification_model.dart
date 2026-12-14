import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:meta/meta.dart';

import '../../../constants/app_constants.dart';
import '../../../enums/driver_status.dart';
import '../../../enums/notification_channel_kind.dart';
import '../../../enums/push_notification_type.dart';
import '../../../enums/ride_removal_reason.dart';
import '../../../utils/json_utils.dart';

/// One push notification, from FCM ([PushNotificationModel.fromRemoteMessage])
/// or from a tapped local notification's payload
/// ([PushNotificationModel.fromPayload]).
///
/// Field names follow the API's notification item (`notificationId`,
/// `bookingId`, `type`, `title`, `message`). FCM `data` values are strings,
/// so JSON sent as a string (`"data": "{…}"`) is decoded and flattened.
@immutable
class PushNotificationModel {
  const PushNotificationModel({
    required this.id,
    this.title,
    this.body,
    this.type = PushNotificationType.other,
    this.bookingId,
    this.ticketId,
    this.receiverId,
    this.conversationId,
    this.senderId,
    this.senderName,
    this.chatMessageId,
    this.offerStartedAt,
    this.offerExpiresAt,
    this.offerDurationSeconds,
    this.extendedHours,
    this.changedBy,
    this.destName,
    this.assigned,
    this.offerClosedReason,
    this.data = const <String, dynamic>{},
  });

  /// From an FCM message: the `notification` block gives the title and body,
  /// `data` the rest. The server's `notificationId` wins over FCM's message id.
  factory PushNotificationModel.fromRemoteMessage(RemoteMessage message) =>
      PushNotificationModel.fromData(
        message.data,
        title: message.notification?.title,
        body: message.notification?.body,
        messageId: message.messageId,
      );

  /// From [data] (FCM `data`, or a decoded [toPayload]). [title] / [body] /
  /// [messageId] are used only when [data] has none.
  factory PushNotificationModel.fromData(
    Map<String, dynamic> data, {
    String? title,
    String? body,
    String? messageId,
  }) {
    final flat = _flatten(data);
    return PushNotificationModel(
      id:
          _text(flat[_Keys.notificationId]) ??
          _text(flat[_Keys.id]) ??
          _text(messageId) ??
          '',
      title: _text(flat[_Keys.title]) ?? _text(title),
      body:
          _text(flat[_Keys.message]) ?? _text(flat[_Keys.body]) ?? _text(body),
      type: PushNotificationType.fromName(_text(flat[_Keys.type])),
      bookingId: _text(flat[_Keys.bookingId]),
      ticketId: _text(flat[_Keys.ticketId]),
      receiverId: _text(flat[_Keys.receiverId]),
      conversationId: _text(flat[_Keys.conversationId]),
      senderId: _text(flat[_Keys.senderId]),
      senderName: _text(flat[_Keys.senderName]),
      chatMessageId: _text(flat[_Keys.messageId]),
      offerStartedAt: JsonUtils.fromEpochSeconds(flat[_Keys.offerStartedAt]),
      offerExpiresAt: JsonUtils.fromEpochSeconds(flat[_Keys.offerExpiresAt]),
      offerDurationSeconds: JsonUtils.toInt(flat[_Keys.offerDurationSeconds]),
      extendedHours: JsonUtils.toNum(flat[_Keys.extendedHours]),
      changedBy: _text(flat[_Keys.changedBy]),
      destName: _text(flat[_Keys.destName]),
      assigned: DriverStatus.fromApi(_text(flat[_Keys.assigned])),
      offerClosedReason: RideRemovalReason.fromOfferClosed(
        _text(flat[_Keys.reason]),
      ),
      data: flat,
    );
  }

  /// From a local notification's payload (written by [toPayload]). Returns
  /// null when the payload is empty or not a JSON object.
  static PushNotificationModel? fromPayload(String? payload) {
    if (payload == null || payload.trim().isEmpty) return null;
    final decoded = _decodeJson(payload);
    if (decoded is! Map) return null;
    return PushNotificationModel.fromData(Map<String, dynamic>.from(decoded));
  }

  /// Server notification id, else FCM message id; empty when neither exists.
  final String id;
  final String? title;
  final String? body;

  /// The server's notification type; unknown values are `other`. The raw
  /// value stays in [data].
  final PushNotificationType type;

  /// The ride this push is about, when it is about one.
  final String? bookingId;

  /// The ride's ticket number. Missing on `rideHoursExtended` and
  /// `rideDestUpdated`.
  final String? ticketId;

  /// The account the push was sent to (this driver).
  final String? receiverId;

  /// Chat pushes (`newMessage`): the conversation and who wrote.
  final String? conversationId;
  final String? senderId;
  final String? senderName;

  /// The chat message's own id (`messageId`, not FCM's message id).
  final String? chatMessageId;

  /// `driverAssigned` on a dispatch offer: when it was sent, when it ends
  /// (server clock) and its total length (none on an admin assignment). The
  /// countdown uses the fetched ride's timing instead.
  final DateTime? offerStartedAt;
  final DateTime? offerExpiresAt;
  final int? offerDurationSeconds;

  /// `rideHoursExtended`: hours added.
  final num? extendedHours;

  /// `rideHoursExtended` / `rideDestUpdated`: who changed it (`User`).
  final String? changedBy;

  /// `rideDestUpdated`: the new destination's name.
  final String? destName;

  /// `rideCancelledToAdmin`: this driver's answer before the ride moved.
  final DriverStatus? assigned;

  /// `rideOfferClosed`: why the offer closed (`reason`: `taken`, `expired`,
  /// `withdrawn`); null when unknown.
  final RideRemovalReason? offerClosedReason;

  /// A dispatch offer rather than an admin assignment.
  bool get isOffer =>
      type == PushNotificationType.driverAssigned && offerExpiresAt != null;

  /// Why the ride left this driver, for a removal push; null otherwise.
  RideRemovalReason? get removalReason =>
      type == PushNotificationType.rideOfferClosed
      ? offerClosedReason ?? RideRemovalReason.unavailable
      : RideRemovalReason.fromPush(type);

  /// The system notification of the offer this push is about
  /// (`offer_<bookingId>`: Android tag, iOS collapse id): set on an offer
  /// and on `rideOfferClosed`, which removes it.
  String? get offerNotificationTag => switch (bookingId) {
    final id? when isOffer || type == PushNotificationType.rideOfferClosed =>
      '${AppConstants.offerNotificationTagPrefix}$id',
    _ => null,
  };

  /// Every `data` field, nested JSON decoded and flattened.
  final Map<String, dynamic> data;

  bool get hasContent => (title ?? '').isNotEmpty || (body ?? '').isNotEmpty;

  /// The channel this push is shown on.
  NotificationChannelKind get channel =>
      NotificationChannelKind.forBooking(hasBooking: bookingId != null);

  /// Identifies this push to skip duplicates; falls back to its content.
  String get dedupeId => id.isNotEmpty ? id : '$title|$body';

  /// Local notification id: a stable positive int from [dedupeId], so the
  /// same push replaces itself instead of stacking.
  int get localId => dedupeId.hashCode & 0x7fffffff;

  /// JSON for a local notification's payload; [fromPayload] reads it back.
  /// (A `Map.toString()` payload can't be parsed back, so JSON is used.)
  String toPayload() => jsonEncode(<String, dynamic>{
    ...data,
    if (id.isNotEmpty) _Keys.notificationId: id,
    if (title != null) _Keys.title: title,
    if (body != null) _Keys.message: body,
  });

  // ── Parsing helpers ──

  /// Decodes JSON-string values and lifts a nested `data` object to the top
  /// (top-level keys win), so every field is one lookup away.
  static Map<String, dynamic> _flatten(Map<String, dynamic> raw) {
    final flat = <String, dynamic>{};
    final nested = _decodeJson(raw[_Keys.data]);
    if (nested is Map) {
      for (final entry in nested.entries) {
        flat[entry.key.toString()] = _decodeJson(entry.value);
      }
    }
    for (final entry in raw.entries) {
      if (entry.key == _Keys.data && nested is Map) continue;
      flat[entry.key] = _decodeJson(entry.value);
    }
    return flat;
  }

  /// A JSON object or list sent as a string, decoded; anything else as is.
  static Object? _decodeJson(Object? value) {
    if (value is! String) return value;
    final text = value.trim();
    if (!text.startsWith('{') && !text.startsWith('[')) return value;
    try {
      return jsonDecode(text);
    } on FormatException {
      return value;
    }
  }

  /// Non-empty trimmed text, else null.
  static String? _text(Object? value) {
    if (value == null || value is Map || value is List) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}

/// Payload keys (API notification item fields + FCM fallbacks).
@immutable
abstract final class _Keys {
  const _Keys._();

  static const String notificationId = 'notificationId';
  static const String id = 'id';
  static const String title = 'title';
  static const String message = 'message';
  static const String body = 'body';
  static const String type = 'type';
  static const String bookingId = 'bookingId';
  static const String ticketId = 'ticketId';
  static const String receiverId = 'receiverId';
  static const String conversationId = 'conversationId';
  static const String senderId = 'senderId';
  static const String senderName = 'senderName';
  static const String messageId = 'messageId';
  static const String offerStartedAt = 'offerStartedAt';
  static const String offerExpiresAt = 'offerExpiresAt';
  static const String offerDurationSeconds = 'offerDurationSeconds';
  static const String extendedHours = 'extendedHours';
  static const String changedBy = 'changedBy';
  static const String destName = 'destName';
  static const String assigned = 'assigned';
  static const String reason = 'reason';
  static const String data = 'data';
}

/// Readable summary of an incoming FCM message for the console log.
/// Logs are off in release builds (`ConsoleLoggerService`), so the content
/// never reaches a production log.
extension RemoteMessageLog on RemoteMessage {
  String get logSummary {
    final n = notification;
    return [
      'id: $messageId',
      'from: $from',
      'sentTime: $sentTime',
      'title: ${n?.title}',
      'body: ${n?.body}',
      'data: $data',
    ].join(' | ');
  }
}
