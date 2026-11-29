import 'package:flutter/foundation.dart';

/// User agents and device metadata reported by the native platform.
///
/// Obtain an instance with `FlutterUserAgent.load()`.
@immutable
final class const UserAgentInfo({
  /// The default HTTP user agent of the platform.
  ///
  /// * Android: the `http.agent` system property, for example
  ///   `Dalvik/2.1.0 (Linux; U; Android 16; sdk_gphone64_arm64 Build/BP41.250916.009.A1)`.
  /// * iOS: a `CFNetwork` style user agent, for example
  ///   `CFNetwork/3896.200.61 Darwin/27.2.0 (iPhone_18_Pro iOS/27.2)`.
  required final String userAgent,

  /// The default user agent of the platform WebView, or `null` if it could
  /// not be determined (for example when no WebView implementation is
  /// installed on Android).
  required final String? webViewUserAgent,

  /// [userAgent] prefixed with the application token, for example
  /// `example/1.0.0.42 Dalvik/2.1.0 (...)`.
  required final String packageUserAgent,

  /// The operating system name, for example `Android`, `iOS` or `iPadOS`.
  required final String systemName,

  /// The operating system version, for example `16` or `27.0`.
  required final String systemVersion,

  /// The user-visible application name.
  required final String applicationName,

  /// The application version (Android `versionName`, iOS
  /// `CFBundleShortVersionString`).
  required final String applicationVersion,

  /// The application build number (Android `versionCode`, iOS
  /// `CFBundleVersion`).
  required final String buildNumber,

  /// A human readable device name.
  ///
  /// * Android: manufacturer and model, for example `Google Pixel 10`.
  /// * iOS: the marketing name, for example `iPhone 17 Pro` or
  ///   `iPad Pro 11-inch (M5)`. Unknown hardware falls back to the device
  ///   family (`iPhone`, `iPad`, ...) or the raw identifier.
  required final String deviceName,

  /// Platform specific details. Use pattern matching to access them:
  ///
  /// ```dart
  /// switch (info.platform) {
  ///   case AndroidDetails(:final sdkInt): print('API $sdkInt');
  ///   case IosDetails(:final deviceIdentifier): print(deviceIdentifier);
  /// }
  /// ```
  required final PlatformDetails platform,
}) {
  /// Returns all values as a flat map, for logging or for building a custom
  /// user agent.
  Map<String, Object?> toMap() => {
    'userAgent': userAgent,
    'webViewUserAgent': webViewUserAgent,
    'packageUserAgent': packageUserAgent,
    'systemName': systemName,
    'systemVersion': systemVersion,
    'applicationName': applicationName,
    'applicationVersion': applicationVersion,
    'buildNumber': buildNumber,
    'deviceName': deviceName,
    ...platform.toMap(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserAgentInfo &&
          other.userAgent == userAgent &&
          other.webViewUserAgent == webViewUserAgent &&
          other.packageUserAgent == packageUserAgent &&
          other.systemName == systemName &&
          other.systemVersion == systemVersion &&
          other.applicationName == applicationName &&
          other.applicationVersion == applicationVersion &&
          other.buildNumber == buildNumber &&
          other.deviceName == deviceName &&
          other.platform == platform;

  @override
  int get hashCode => Object.hash(
    userAgent,
    webViewUserAgent,
    packageUserAgent,
    systemName,
    systemVersion,
    applicationName,
    applicationVersion,
    buildNumber,
    deviceName,
    platform,
  );

  @override
  String toString() => 'UserAgentInfo(${toMap()})';
}

/// Platform specific details of a [UserAgentInfo].
///
/// This is a sealed type: a `switch` over [AndroidDetails] and [IosDetails] is
/// exhaustive.
@immutable
sealed class PlatformDetails {
  const PlatformDetails();

  /// Returns the platform specific values as a flat map.
  Map<String, Object?> toMap();
}

/// Details only available on Android.
final class const AndroidDetails({
  /// The application package name, for example `com.example.app`.
  required final String packageName,

  /// The last segment of [packageName], for example `app`. It is used as the
  /// application token in `UserAgentInfo.packageUserAgent`.
  required final String shortPackageName,

  /// The device manufacturer (`Build.MANUFACTURER`), for example `Google`.
  required final String manufacturer,

  /// The device model (`Build.MODEL`), for example `Pixel 10`.
  required final String model,

  /// The Android API level (`Build.VERSION.SDK_INT`), for example `36`.
  required final int sdkInt,
}) extends PlatformDetails {
  @override
  Map<String, Object?> toMap() => {
    'packageName': packageName,
    'shortPackageName': shortPackageName,
    'manufacturer': manufacturer,
    'model': model,
    'sdkInt': sdkInt,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AndroidDetails &&
          other.packageName == packageName &&
          other.shortPackageName == shortPackageName &&
          other.manufacturer == manufacturer &&
          other.model == model &&
          other.sdkInt == sdkInt;

  @override
  int get hashCode =>
      Object.hash(packageName, shortPackageName, manufacturer, model, sdkInt);

  @override
  String toString() => 'AndroidDetails(${toMap()})';
}

/// Details only available on iOS.
final class const IosDetails({
  /// The raw hardware identifier, for example `iPhone18,1`. On the simulator
  /// this is the identifier of the simulated device.
  required final String deviceIdentifier,

  /// The Darwin kernel version, for example `27.0.0`.
  required final String darwinVersion,

  /// The CFNetwork framework version, for example `3896.200.61`.
  required final String cfNetworkVersion,

  /// Whether the app runs in the iOS Simulator.
  required final bool isSimulator,
}) extends PlatformDetails {
  @override
  Map<String, Object?> toMap() => {
    'deviceIdentifier': deviceIdentifier,
    'darwinVersion': darwinVersion,
    'cfNetworkVersion': cfNetworkVersion,
    'isSimulator': isSimulator,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IosDetails &&
          other.deviceIdentifier == deviceIdentifier &&
          other.darwinVersion == darwinVersion &&
          other.cfNetworkVersion == cfNetworkVersion &&
          other.isSimulator == isSimulator;

  @override
  int get hashCode => Object.hash(
    deviceIdentifier,
    darwinVersion,
    cfNetworkVersion,
    isSimulator,
  );

  @override
  String toString() => 'IosDetails(${toMap()})';
}
