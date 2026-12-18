import UIKit
import Flutter
import os

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let startupLog = Logger(subsystem: "com.boycearmory.investing", category: "startup")

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    startupLog.info("iOS application launch")

    // Scene-based apps register Flutter plugins after this callback. Firebase
    // Messaging 16.7.0 supports early delegate setup without manually starting
    // APNs registration or accessing a not-yet-initialized FIRApp.
    FLTFirebaseMessagingPlugin.configureNotificationCenterDelegate()

    return super.application(
      application,
      didFinishLaunchingWithOptions: launchOptions
    )
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    startupLog.info("Flutter engine initialized; registering plugins")
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    startupLog.info("Flutter plugins registered")
  }
}
