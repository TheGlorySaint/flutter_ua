import Flutter
import Testing
import UIKit

@testable import flutter_ua

// Unit tests for the Swift part of the plugin. Run them from Xcode (Product >
// Test) or with:
//   xcodebuild test -workspace example/ios/Runner.xcworkspace -scheme Runner \
//     -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
// after building the example once with `flutter build ios --simulator`.

struct DeviceNamesTests {

  @Test(arguments: [
    ("iPhone19,2", "iPhone 18 Pro"),
    ("iPhone19,3", "iPhone 18 Pro Max"),
    ("iPhone19,7", "iPhone 18 Pro Max"),
    ("iPhone19,4", "iPhone Duo"),
    ("iPad17,1", "iPad Pro 11-inch (M5)"),
    ("iPad8,1", "iPad Pro 11-inch (1st generation)"),
  ])
  func knownIdentifiers(identifier: String, expected: String) {
    #expect(DeviceNames.name(for: identifier) == expected)
  }

  @Test(arguments: [
    ("iPhone99,1", "iPhone"),
    ("iPad99,1", "iPad"),
    ("iPod99,1", "iPod touch"),
    ("AppleTV99,1", "Apple TV"),
    ("arm64", "arm64"),
    ("", "Unknown"),
  ])
  func unknownIdentifiersFallBack(identifier: String, expected: String) {
    #expect(DeviceNames.name(for: identifier) == expected)
  }

  @Test(arguments: [
    ("iPhone 18 Pro", "iPhone_18_Pro"),
    ("iPad Pro 11-inch (M5)", "iPad_Pro_11-inch_M5"),
    ("iPad mini (A17 Pro)", "iPad_mini_A17_Pro"),
    ("Mac14,2", "Mac14_2"),
    ("  (x)  ", "x"),
    ("日本語", "Unknown"),
  ])
  func userAgentTokens(name: String, expected: String) {
    #expect(DeviceNames.userAgentToken(for: name) == expected)
  }
}

struct FlutterUserAgentPluginTests {

  @Test @MainActor func reportsIosData() async throws {
    let data = try await FlutterUserAgentPlugin().getUserAgentData()

    #expect(data.android == nil)
    let ios = try #require(data.ios)
    #expect(ios.isSimulator)
    #expect(!ios.deviceIdentifier.isEmpty)
    #expect(data.deviceName == DeviceNames.name(for: ios.deviceIdentifier))
    #expect(data.systemVersion == UIDevice.current.systemVersion)
    #expect(data.userAgent.hasPrefix("CFNetwork/\(ios.cfNetworkVersion) Darwin/\(ios.darwinVersion) ("))
    #expect(ios.cfNetworkVersion != "1.0")
    #expect(data.packageUserAgent.hasSuffix(data.userAgent))
    #expect(data.webViewUserAgent?.hasPrefix("Mozilla/5.0") == true)
  }
}
