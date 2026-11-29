## 2.0.0

This is a major release with breaking API changes. See **Migrating from 1.x** below.

### Breaking changes

- New typed Dart API. `FlutterUserAgent.load()` returns a `UserAgentInfo` with typed fields. Platform-specific values are in a sealed `PlatformDetails` type (`AndroidDetails` / `IosDetails`) that you can match with `switch`.
- Removed `FlutterUserAgent.init()`, `release()`, `userAgent`, `webViewUserAgent`, `properties`, `getProperty()` and `getPropertyAsync()`.
- `buildNumber` is now a `String` on both platforms. On Android it used to be an `int`.
- Removed the Android-only `applicationBuildNumber` legacy key. Use `buildNumber`.
- Minimum versions: Dart 3.13, Flutter 3.47, Android API 24 (Android 7.0), iOS 15.0.
- iOS `deviceName` is now the clean marketing name (`iPhone 17 Pro`, `iPad Pro 11-inch (M5)`) instead of the 1.x form (`iPhone/17_Pro`, `iPad_Air_WiFi`). The raw identifier is still available as `IosDetails.deviceIdentifier`.
- The device token in the iOS `userAgent` is derived from the marketing name, for example `(iPhone_17_Pro iOS/27.0)` instead of `(iPhone/17_Pro iOS/18.4)`.
- Unknown iOS hardware now falls back to `iPod touch` and `Apple TV` instead of `iPod` and `AppleTV`. The `iPhone` and `iPad` fallbacks are unchanged.

### Added

- `FlutterUserAgent.load({bool refresh = false})`. Results are cached, concurrent calls share one platform call, and a stale result never overwrites a newer one.
- `FlutterUserAgent.cached` and `FlutterUserAgent.clearCache()`.
- `UserAgentInfo.toMap()` for logging or building a custom user agent.
- `AndroidDetails.sdkInt` (Android API level).
- Type-safe platform communication generated with [Pigeon](https://pub.dev/packages/pigeon) instead of an untyped method channel.
- New Apple devices: iPhone 18 Pro, iPhone 18 Pro Max, iPhone Duo, iPad Pro 11-inch and 13-inch (M5), iPad Air 11-inch and 13-inch (M4), iPad mini (A20 Pro) and Apple TV 4K (4th generation).
- Swift Package Manager support. CocoaPods keeps working.
- iOS privacy manifest (`PrivacyInfo.xcprivacy`): the plugin collects no data and uses no required reason APIs.

### Changed

- Android: rewritten in Kotlin. Builds with Android Gradle Plugin 9 and its built-in Kotlin support, without applying the Kotlin Gradle plugin. compileSdk 36, Java 17. Works in apps with `android.builtInKotlin` set to either `true` or `false`.
- Android: reads the version code with `PackageInfo.longVersionCode` and package info with `PackageInfoFlags` on newer Android versions instead of the deprecated APIs.
- iOS: rewritten in Swift.
- The example app was regenerated with Flutter 3.50 (Kotlin, Swift, UIScene, Swift Package Manager) and uses the `material_ui` package.

### Fixed

- iOS: the CFNetwork version in `userAgent` was `1.0` on iOS 26 and later. It is now the real version (for example `CFNetwork/3860.500.112`), read from `CFBundleVersion`, the same value URLSession uses in its own user agent.
- iOS: corrected wrong iPad names: iPad Pro 11-inch 1st, 2nd and 3rd generation (labelled as 3rd, 4th and 5th), iPad Pro 13-inch (M4) (labelled 12.9-inch 7th generation) and iPad Air 13-inch (M2) (labelled as iPad Air 7th generation). Names were cross-checked against Xcode 27.2's device data.
- iOS: removed `iPad1,2`, an identifier that no reliable source confirms.
- Android: `webViewUserAgent` is now `null` when no WebView implementation is available, instead of the whole call failing.
- Android: the example app crashed on launch because its `namespace` did not match the package of `MainActivity`.

### Migrating from 1.x

| 1.x | 2.0.0 |
| --- | --- |
| `await FlutterUserAgent.init()` | `final info = await FlutterUserAgent.load()` |
| `await FlutterUserAgent.init(force: true)` | `await FlutterUserAgent.load(refresh: true)` |
| `FlutterUserAgent.release()` | `FlutterUserAgent.clearCache()` |
| `FlutterUserAgent.userAgent` | `info.userAgent` |
| `FlutterUserAgent.webViewUserAgent` | `info.webViewUserAgent` |
| `FlutterUserAgent.properties` | `info.toMap()` |
| `getProperty('deviceName')` | `info.deviceName` |
| `getProperty('isEmulator')` | `(info.platform as IosDetails).isSimulator` |
| `getProperty('cfnetworkVersion')` | `(info.platform as IosDetails).cfNetworkVersion` |
| `getProperty('deviceManufacturer')` / `getProperty('deviceModel')` | `(info.platform as AndroidDetails).manufacturer` / `.model` |

## 1.0.2

- Add current Apple hardware identifiers, including iPhone 16e and the latest iPad Air/iPad variants.
- Add iOS `deviceIdentifier` to constants so unknown hardware (for example `iPhone19,1`) can still be inspected.
- Add Android device metadata (`deviceManufacturer`, `deviceModel`, and `deviceName`) for easier user-agent customization.
- Keep backward-compatible iOS fallback naming and return the raw hardware identifier when no family match is available.
- Expand automated tests and run them on pull requests.

## 1.0.1

- fixed issue with pub.dev icon

## 1.0.0

- Initial Plugin Release
