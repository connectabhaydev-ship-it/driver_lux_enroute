import Flutter
import GoogleMaps
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Maps SDK key from env/.env.<flavor> via DartDefines.xcconfig → Info.plist.
    if let key = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String {
      GMSServices.provideAPIKey(key)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DeliveredNotifications") {
      registerNotificationsChannel(messenger: registrar.messenger())
    }
  }

  /// Removes a delivered notification by its string id (an offer push's APNs
  /// collapse id, `offer_<bookingId>`), which flutter_local_notifications
  /// can't address. Used when a `rideOfferClosed` push arrives.
  private func registerNotificationsChannel(messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "com.luxenroute.driver/notifications", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "removeDelivered", let id = call.arguments as? String else {
          result(FlutterMethodNotImplemented)
          return
        }
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [id])
        result(nil)
      }
  }
}
