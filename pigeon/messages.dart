import 'package:pigeon/pigeon.dart';

// Defines the interface between the Dart code and the native Android/iOS code.
//
// After editing this file, regenerate all output files from the package root:
//   dart run pigeon --input pigeon/messages.dart
//
// The generated types are internal to the plugin. The public Dart API lives in
// lib/src/ and converts these messages into typed public classes.

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'flutter_ua',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut:
        'android/src/main/kotlin/io/theglorysaint/flutter_ua/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'io.theglorysaint.flutter_ua'),
    swiftOut: 'ios/flutter_ua/Sources/flutter_ua/Messages.g.swift',
  ),
)
/// Android-only data.
class AndroidPlatformData {
  AndroidPlatformData({
    required this.packageName,
    required this.shortPackageName,
    required this.manufacturer,
    required this.model,
    required this.sdkInt,
  });

  String packageName;
  String shortPackageName;
  String manufacturer;
  String model;
  int sdkInt;
}

/// iOS-only data.
class IosPlatformData {
  IosPlatformData({
    required this.deviceIdentifier,
    required this.darwinVersion,
    required this.cfNetworkVersion,
    required this.isSimulator,
  });

  String deviceIdentifier;
  String darwinVersion;
  String cfNetworkVersion;
  bool isSimulator;
}

/// Everything the native side reports. Exactly one of [android] and [ios] is
/// set, matching the platform that produced the message.
class UserAgentData {
  UserAgentData({
    required this.userAgent,
    required this.webViewUserAgent,
    required this.packageUserAgent,
    required this.systemName,
    required this.systemVersion,
    required this.applicationName,
    required this.applicationVersion,
    required this.buildNumber,
    required this.deviceName,
    required this.android,
    required this.ios,
  });

  String userAgent;
  String? webViewUserAgent;
  String packageUserAgent;
  String systemName;
  String systemVersion;
  String applicationName;
  String applicationVersion;
  String buildNumber;
  String deviceName;
  AndroidPlatformData? android;
  IosPlatformData? ios;
}

@HostApi()
abstract class UserAgentHostApi {
  /// Collects the user agents and device metadata on the native side.
  @async
  UserAgentData getUserAgentData();
}
