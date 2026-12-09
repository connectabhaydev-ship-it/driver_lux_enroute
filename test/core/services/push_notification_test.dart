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
        'type': 'driver_arrived',
        'title': 'Driver assigned',
        'message': 'Your driver is on the way',
      }, messageId: 'fcm-1');
      expect(push.id, 'n-1');
      expect(push.bookingId, 'b-9');
      expect(push.type, PushNotificationType.driverArrived);
      expect(push.title, 'Driver assigned');
      expect(push.body, 'Your driver is on the way');
      expect(push.channel, NotificationChannelKind.bookings);
    });

    test('decodes nested JSON sent as a string; top level wins', () {
      final push = PushNotificationModel.fromData(
        {
          'data': jsonEncode({'bookingId': 'b-1', 'type': 'nested'}),
          'type': 'driverArrived',
        },
        title: 'T',
        body: 'B',
        messageId: 'fcm-2',
      );
      expect(push.bookingId, 'b-1');
      expect(push.type, PushNotificationType.driverArrived);
      expect(push.id, 'fcm-2');
      expect((push.title, push.body), ('T', 'B'));
    });

    test('reads the real driverArrived push from the backend', () {
      final push = PushNotificationModel.fromData(const {
        'receiverId': 'r-1',
        'driverName': 'Test Driver',
        'body': 'Test Driver has reached the pickup location.',
        'type': 'driverArrived',
        'title': 'Your ride has arrived!',
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        'ticketId': 'TEST123',
        'bookingId': 'test-booking',
      }, messageId: 'fcm-3');
      expect(push.id, 'fcm-3');
      expect(push.type, PushNotificationType.driverArrived);
      expect(push.driverName, 'Test Driver');
      expect(push.ticketId, 'TEST123');
      expect(push.body, 'Test Driver has reached the pickup location.');
      expect(push.channel, NotificationChannelKind.bookings);
      expect(
        PushNotificationType.fromName('unknownType'),
        PushNotificationType.other,
      );
    });

    test('every customer type parses; only ride types update a booking', () {
      for (final type in PushNotificationType.values) {
        expect(PushNotificationType.fromName(type.name), type);
      }
      expect(
        PushNotificationType.fromName('RIDE_STARTED'),
        PushNotificationType.rideStarted,
      );
      final notBooking = {
        PushNotificationType.referralUsed,
        PushNotificationType.referralRedeemed,
        PushNotificationType.newMessage,
        PushNotificationType.other,
      };
      for (final type in PushNotificationType.values) {
        expect(
          type.isBookingUpdate,
          !notBooking.contains(type),
          reason: '$type',
        );
      }
    });

    test('reads chat, waiting, extension and amount fields as types', () {
      final push = PushNotificationModel.fromData(const {
        'type': 'waitingStart',
        'bookingId': 'b-1',
        'conversationId': 'c-1',
        'senderId': 's-1',
        'freeWaitingMins': '15',
        'waitingTimeStartAt': '1767225600',
        'extendedHours': '2',
        'amount': '42.5',
      });
      expect(push.type, PushNotificationType.waitingStart);
      expect(push.conversationId, 'c-1');
      expect(push.senderId, 's-1');
      expect(push.freeWaitingMins, 15);
      expect(push.waitingTimeStartAt?.toUtc(), DateTime.utc(2026));
      expect(push.extendedHours, 2);
      expect(push.amount, 42.5);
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

    test('other pushes have no driver destination yet', () {
      for (final type in PushNotificationType.values) {
        if (type == PushNotificationType.newMessage) continue;
        expect(
          resolveNotificationRoute(
            PushNotificationModel(id: '1', type: type, bookingId: 'b-1'),
          ),
          isNull,
          reason: '$type',
        );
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
