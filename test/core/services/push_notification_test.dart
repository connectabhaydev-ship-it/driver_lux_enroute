import 'dart:convert';

import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/services/notification_service/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PushNotificationModel', () {
    test('reads the API notification fields from FCM data', () {
      final push = PushNotificationModel.fromData(const {
        'notificationId': 'n-1',
        'bookingId': 'b-9',
        'type': 'driver_assigned',
        'title': 'New ride',
        'message': 'A new ride is waiting',
      }, messageId: 'fcm-1');
      expect(push.id, 'n-1');
      expect(push.bookingId, 'b-9');
      expect(push.type, PushNotificationType.driverAssigned);
      expect(push.title, 'New ride');
      expect(push.body, 'A new ride is waiting');
      expect(push.channel, NotificationChannelKind.bookings);
    });

    test('decodes nested JSON sent as a string; top level wins', () {
      final push = PushNotificationModel.fromData(
        {
          'data': jsonEncode({'bookingId': 'b-1', 'type': 'nested'}),
          'type': 'rideDestUpdated',
        },
        title: 'T',
        body: 'B',
        messageId: 'fcm-2',
      );
      expect(push.bookingId, 'b-1');
      expect(push.type, PushNotificationType.rideDestUpdated);
      expect(push.id, 'fcm-2');
      expect((push.title, push.body), ('T', 'B'));
    });

    test('a driverAssigned offer has offerExpiresAt; an assignment none', () {
      final offer = PushNotificationModel.fromData(const {
        'type': 'driverAssigned',
        'title': 'New ride request',
        'body': 'Accept before it expires.',
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        'receiverId': 'd-1',
        'bookingId': 'b-1',
        'ticketId': 'T1',
        'offerStartedAt': '1767225570',
        'offerExpiresAt': '1767225600',
        'offerDurationSeconds': '30',
      }, messageId: 'fcm-3');
      expect(offer.isOffer, isTrue);
      expect(offer.offerExpiresAt?.toUtc(), DateTime.utc(2026));
      expect(offer.offerStartedAt, isNotNull);
      expect(offer.offerDurationSeconds, 30);
      expect((offer.receiverId, offer.ticketId), ('d-1', 'T1'));
      final assignment = PushNotificationModel.fromData(const {
        'type': 'driverAssigned',
        'bookingId': 'b-1',
      });
      expect(assignment.isOffer, isFalse);
      expect(
        PushNotificationType.fromName('unknownType'),
        PushNotificationType.other,
      );
    });

    test('reads change and reassign fields as types', () {
      final extended = PushNotificationModel.fromData(const {
        'type': 'rideHoursExtended',
        'bookingId': 'b-1',
        'extendedHours': '2',
        'changedBy': 'User',
      });
      expect(extended.extendedHours, 2);
      expect(extended.changedBy, 'User');
      final moved = PushNotificationModel.fromData(const {
        'type': 'rideDestUpdated',
        'destName': 'Airport',
      });
      expect(moved.destName, 'Airport');
      final reassigned = PushNotificationModel.fromData(const {
        'type': 'rideCancelledToAdmin',
        'assigned': 'accept',
      });
      expect(reassigned.assigned, DriverStatus.accept);
      final chat = PushNotificationModel.fromData(const {
        'type': 'newMessage',
        'conversationId': 'c-1',
        'senderId': 's-1',
      });
      expect((chat.conversationId, chat.senderId), ('c-1', 's-1'));
    });

    test('every driver type parses; changes reload, cancels remove', () {
      for (final type in PushNotificationType.values) {
        expect(PushNotificationType.fromName(type.name), type);
      }
      expect(
        PushNotificationType.fromName('RIDE_CANCELLED_TO_DRIVER'),
        PushNotificationType.rideCancelledToDriver,
      );
      expect(
        {
          for (final t in PushNotificationType.values)
            if (t.isRideChange) t,
        },
        {
          PushNotificationType.driverAssigned,
          PushNotificationType.rideHoursExtended,
          PushNotificationType.rideDestUpdated,
        },
      );
      expect(
        {
          for (final t in PushNotificationType.values)
            if (t.isRideRemoval) t,
        },
        {
          PushNotificationType.rideCancelledToDriver,
          PushNotificationType.rideCancelledToAdmin,
          PushNotificationType.rideOfferClosed,
        },
      );
      expect(PushNotificationType.newMessage.isRideUpdate, isFalse);
    });

    test('rideOfferClosed: typed reason, offer tag, removal reason', () {
      PushNotificationModel closed(String? reason) =>
          PushNotificationModel.fromData({
            'type': 'rideOfferClosed',
            'bookingId': 'b-7',
            'ticketId': 'T-7',
            'receiverId': 'd-1',
            'reason': ?reason,
          });
      expect(closed('taken').offerClosedReason, RideRemovalReason.taken);
      expect(closed('expired').removalReason, RideRemovalReason.expired);
      expect(closed('withdrawn').removalReason, RideRemovalReason.withdrawn);
      expect(closed('odd').removalReason, RideRemovalReason.unavailable);
      expect(closed(null).offerNotificationTag, 'offer_b-7');
      expect(closed('taken').hasContent, isFalse);

      final offer = PushNotificationModel.fromData(const {
        'type': 'driverAssigned',
        'bookingId': 'b-8',
        'offerExpiresAt': '1800000000',
      });
      expect(offer.offerNotificationTag, 'offer_b-8');
      expect(offer.removalReason, isNull);
      // An admin assignment (no offer timing) has no offer notification.
      expect(
        PushNotificationModel.fromData(const {
          'type': 'driverAssigned',
          'bookingId': 'b-9',
        }).offerNotificationTag,
        isNull,
      );
    });

    test('payload round-trips', () {
      const push = PushNotificationModel(
        id: 'n-2',
        title: 'Hi',
        body: 'There',
        bookingId: 'b-2',
        data: {'bookingId': 'b-2'},
      );
      final back = PushNotificationModel.fromPayload(push.toPayload())!;
      expect(back.id, 'n-2');
      expect(back.bookingId, 'b-2');
      expect((back.title, back.body), ('Hi', 'There'));
      expect(back.localId, push.localId);
    });

    test('bad payloads give null; no booking means the general channel', () {
      expect(PushNotificationModel.fromPayload(null), isNull);
      expect(PushNotificationModel.fromPayload('{a=1}'), isNull);
      expect(PushNotificationModel.fromPayload('[1]'), isNull);
      final push = PushNotificationModel.fromData(const {'title': 'x'});
      expect(push.channel, NotificationChannelKind.general);
      expect(push.dedupeId, 'x|null');
    });
  });

  group('notification routing', () {
    test('a chat push opens the chat with its sender, pushed', () {
      final route = resolveNotificationRoute(
        PushNotificationModel.fromData(const {
          'type': 'newMessage',
          'senderId': 'u1',
          'senderName': 'Sam Rider',
          'conversationId': 'd1.u1',
          'messageId': 'm1',
        }),
      );
      expect(route, isA<ChatNotificationRoute>());
      expect(route!.push, isTrue);
      expect(route.location, '/chat?peerId=u1&name=Sam+Rider');
      expect(
        resolveNotificationRoute(
          const PushNotificationModel(
            id: '1',
            type: PushNotificationType.newMessage,
          ),
        ),
        isNull,
        reason: 'no sender',
      );
    });

    test('ride pushes open History → Upcoming; others open nothing', () {
      for (final type in PushNotificationType.values) {
        if (type == PushNotificationType.newMessage) continue;
        final route = resolveNotificationRoute(
          PushNotificationModel(id: '1', type: type, bookingId: 'b-1'),
        );
        if (type.isRideUpdate) {
          expect(route, isA<RidesNotificationRoute>(), reason: '$type');
          expect(route!.location, '/history?tab=upcoming');
          expect(route.push, isFalse);
        } else {
          expect(route, isNull, reason: '$type');
        }
      }
    });

    test('waits on splash, drops when signed out, else ready', () {
      NotificationNavigationReadiness at(
        String? location, {
        bool signedIn = true,
      }) => notificationReadiness(
        currentLocation: location,
        splashLocation: '/splash',
        signedIn: signedIn,
      );
      expect(at(null), NotificationNavigationReadiness.wait);
      expect(at('/splash'), NotificationNavigationReadiness.wait);
      expect(
        at('/welcome', signedIn: false),
        NotificationNavigationReadiness.drop,
      );
      expect(at('/home'), NotificationNavigationReadiness.ready);
    });
  });
}
