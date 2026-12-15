import 'dart:async';

import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/services/services.dart';

/// No Firebase in tests: records permission requests, returns a fixed token.
class FakeNotificationService implements BaseNotificationService {
  FakeNotificationService({this.token = 'fcm-token'});

  final String? token;

  String? openConversationId;

  @override
  void setOpenConversation(String? conversationId) =>
      openConversationId = conversationId;
  int permissionRequests = 0;

  /// Add a push here to deliver it as if it arrived in the foreground.
  final StreamController<PushNotificationModel> pushController =
      StreamController<PushNotificationModel>.broadcast();

  @override
  Stream<PushNotificationModel> get pushes => pushController.stream;

  Future<void> close() => pushController.close();

  @override
  Future<void> init() async {}

  @override
  Future<void> requestPermission() async => permissionRequests++;

  /// What [access] answers; a [prompt] moves it to [afterPrompt].
  PermissionAccess accessNow = PermissionAccess.granted;
  PermissionAccess afterPrompt = PermissionAccess.granted;
  int prompts = 0;

  @override
  Future<PermissionAccess> access() async => accessNow;

  @override
  Future<PermissionAccess> prompt() async {
    prompts++;
    return accessNow = afterPrompt;
  }

  @override
  Future<String?> deviceToken() async => token;
}
