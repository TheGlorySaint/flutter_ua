import Flutter
import UIKit
import WebKit

/// Collects the user agents and device metadata on iOS.
public final class FlutterUserAgentPlugin: NSObject, FlutterPlugin, UserAgentHostApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    UserAgentHostApiSetup.setUp(
      binaryMessenger: registrar.messenger(), api: FlutterUserAgentPlugin())
  }

  // UIDevice and WKWebView must be used on the main thread. The generated
  // handler also calls this from a @MainActor task.
  @MainActor
  func getUserAgentData() async throws -> UserAgentData {
    let device = UIDevice.current
    let bundle = Bundle.main
    let applicationName = bundle.object(forInfoDictionaryKey: "CFBundleName") as? String ?? ""
    let applicationVersion =
      bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    let buildNumber = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
    let cfNetworkVersion = Self.cfNetworkVersion()
    let darwinVersion = Self.darwinVersion()
    let (deviceIdentifier, isSimulator) = Self.deviceIdentifier()
    let deviceName = DeviceNames.name(for: deviceIdentifier)

    let userAgent =
      "CFNetwork/\(cfNetworkVersion) Darwin/\(darwinVersion) "
      + "(\(DeviceNames.userAgentToken(for: deviceName)) \(device.systemName)/\(device.systemVersion))"

    return UserAgentData(
      userAgent: userAgent,
      webViewUserAgent: await Self.webViewUserAgent(),
      packageUserAgent: "\(applicationName)/\(applicationVersion).\(buildNumber) \(userAgent)",
      systemName: device.systemName,
      systemVersion: device.systemVersion,
      applicationName: applicationName,
      applicationVersion: applicationVersion,
      buildNumber: buildNumber,
      deviceName: deviceName,
      android: nil,
      ios: IosPlatformData(
        deviceIdentifier: deviceIdentifier,
        darwinVersion: darwinVersion,
        cfNetworkVersion: cfNetworkVersion,
        isSimulator: isSimulator
      )
    )
  }

  /// The hardware identifier, for example `iPhone18,1`. In the simulator it is
  /// the identifier of the simulated device instead of the Mac's architecture.
  private static func deviceIdentifier() -> (identifier: String, isSimulator: Bool) {
    #if targetEnvironment(simulator)
      if let identifier = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"],
        !identifier.isEmpty
      {
        return (identifier, true)
      }
      return (utsnameField(\.machine), true)
    #else
      return (utsnameField(\.machine), false)
    #endif
  }

  /// The CFNetwork version as URLSession reports it in its own user agent, for
  /// example `3860.500.112`. Since iOS 26 `CFBundleShortVersionString` of
  /// CFNetwork is only `1.0`, so `CFBundleVersion` is read first.
  private static func cfNetworkVersion() -> String {
    let bundle = Bundle(identifier: "com.apple.CFNetwork")
    for key in ["CFBundleVersion", "CFBundleShortVersionString"] {
      if let version = bundle?.object(forInfoDictionaryKey: key) as? String, !version.isEmpty {
        return version
      }
    }
    return ""
  }

  /// The Darwin kernel version, for example `27.0.0`.
  private static func darwinVersion() -> String {
    utsnameField(\.release)
  }

  private static func utsnameField<Field>(_ keyPath: KeyPath<utsname, Field>) -> String {
    var info = utsname()
    guard uname(&info) == 0 else {
      return ""
    }
    return withUnsafeBytes(of: info[keyPath: keyPath]) { bytes in
      String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
    }
  }

  /// The default WKWebView user agent, or nil if it cannot be determined.
  @MainActor
  private static func webViewUserAgent() async -> String? {
    let webView = WKWebView(frame: .zero)
    // Keep the web view alive until the asynchronous evaluation has finished.
    defer { withExtendedLifetime(webView) {} }
    return await withCheckedContinuation { continuation in
      webView.evaluateJavaScript("navigator.userAgent") { result, _ in
        continuation.resume(returning: result as? String)
      }
    }
  }
}
