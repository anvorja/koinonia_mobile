import Flutter
import LocalAuthentication
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "KoinoniaLock") else { return }
    FlutterMethodChannel(name: "com.koinonia.app/lock", binaryMessenger: registrar.messenger())
      .setMethodCallHandler { call, result in
        switch call.method {
        case "remember":
          LockGuard.remember()
          result(true)
        case "changed":
          result(LockGuard.changed())
        case "forget":
          LockGuard.forget()
          result(true)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }
}

/// The iPhone gives a mark that is another one when a face or a finger is added or removed. It says nothing about them.
enum LockGuard {
  private static let place = "koinonia_lock"
  private static let none = "none"

  static func remember() {
    guard let now = current() else { return }
    UserDefaults.standard.set(now, forKey: place)
  }

  static func forget() {
    UserDefaults.standard.removeObject(forKey: place)
  }

  /// The first time there is nothing to compare with, so the ones of now are kept.
  static func changed() -> Bool {
    guard let now = current() else { return false }
    guard let before = UserDefaults.standard.string(forKey: place) else {
      remember()
      return false
    }
    return before != now
  }

  /// Nil when it cannot be known now, as after many failed attempts.
  private static func current() -> String? {
    let context = LAContext()
    var failure: NSError?
    if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &failure) {
      return context.evaluatedPolicyDomainState?.base64EncodedString()
    }
    switch failure.map({ LAError(_nsError: $0).code }) {
    case .biometryNotEnrolled, .biometryNotAvailable, .passcodeNotSet:
      return none
    default:
      return nil
    }
  }
}
