# flutter_ua

[![Pub](https://img.shields.io/pub/v/flutter_ua.svg)](https://pub.dev/packages/flutter_ua)
[![Platform](https://img.shields.io/badge/Platform-Android_iOS-blue.svg?longCache=true&style=flat-square)]()
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](/LICENSE)

Retrieve the Android and iOS user agent, the WebView user agent and typed device metadata in Flutter.

## Requirements

| | Minimum |
| --- | --- |
| Flutter | 3.47 |
| Dart | 3.13 |
| Android | API 24 (Android 7.0) |
| iOS | 15.0 |

On iOS the plugin supports both Swift Package Manager and CocoaPods. On Android it works with AGP 9 whether `android.builtInKotlin` is `true` or `false`.

## Usage

```dart
import 'package:flutter_ua/flutter_ua.dart';

final info = await FlutterUserAgent.load();

print(info.userAgent);        // CFNetwork/3896.200.61 Darwin/27.2.0 (iPhone_18_Pro iOS/27.2)
print(info.webViewUserAgent); // Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) ...
print(info.deviceName);       // iPhone 18 Pro

// Platform-specific details are a sealed type, so this switch is exhaustive.
switch (info.platform) {
  case AndroidDetails(:final manufacturer, :final model, :final sdkInt):
    print('$manufacturer $model, API $sdkInt');
  case IosDetails(:final deviceIdentifier, :final isSimulator):
    print('$deviceIdentifier, simulator: $isSimulator');
}
```

`load()` caches its result. Later calls return the cached value, and concurrent calls share one platform call.

- `FlutterUserAgent.load(refresh: true)` fetches fresh values.
- `FlutterUserAgent.cached` returns the last result synchronously, or `null`.
- `FlutterUserAgent.clearCache()` drops the cached result.
- `info.toMap()` returns all values as a flat map, for logging or building your own user agent.

`load()` throws a `PlatformException` if the native side fails, or on platforms other than Android and iOS.

## Example user agents

| System | User agent | WebView user agent |
| --- | --- | --- |
| iOS | `CFNetwork/3896.200.61 Darwin/27.2.0 (iPhone_18_Pro iOS/27.2)` | `Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148` |
| Android | `Dalvik/2.1.0 (Linux; U; Android 16; sdk_gphone64_arm64 Build/BP41.250916.009.A1)` | `Mozilla/5.0 (Linux; Android 16; sdk_gphone64_arm64 Build/BP41.250916.009.A1; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/134.0.6998.135 Mobile Safari/537.36` |

## Available values

`UserAgentInfo` (all platforms):

| Field | Description |
| --- | --- |
| `userAgent` | The default HTTP user agent of the platform. |
| `webViewUserAgent` | The default WebView user agent, or `null` if it cannot be determined. |
| `packageUserAgent` | `userAgent` prefixed with `<app>/<version>.<build>`. |
| `systemName` | `Android`, `iOS` or `iPadOS`. |
| `systemVersion` | The OS version, for example `16` or `27.2`. |
| `applicationName` | The user-visible app name. |
| `applicationVersion` | Android `versionName`, iOS `CFBundleShortVersionString`. |
| `buildNumber` | Android `versionCode`, iOS `CFBundleVersion`. |
| `deviceName` | Android: manufacturer and model. iOS: the marketing name. |
| `platform` | `AndroidDetails` or `IosDetails`, see below. |

`AndroidDetails`: `packageName`, `shortPackageName`, `manufacturer`, `model`, `sdkInt`.

`IosDetails`: `deviceIdentifier` (for example `iPhone19,2`), `darwinVersion`, `cfNetworkVersion`, `isSimulator`.

## iOS device names

The iOS device names cover all iPhone, iPad and iPod touch models up to November 2026, including the iPhone 18 Pro, iPhone 18 Pro Max, iPhone Duo, iPad Pro (M5), iPad Air (M4) and iPad mini (A20 Pro). Unknown future hardware falls back to the device family (`iPhone`, `iPad`, ...), and the raw identifier is always available as `IosDetails.deviceIdentifier`.

## Migrating from 1.x

Version 2.0.0 replaces the untyped API. See the [changelog](CHANGELOG.md#migrating-from-1x) for a mapping from every 1.x call to its replacement.
