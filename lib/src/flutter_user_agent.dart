import 'package:flutter/foundation.dart';
import 'package:flutter_ua/src/messages.g.dart';
import 'package:flutter_ua/src/user_agent_info.dart';

/// Entry point of the plugin.
///
/// ```dart
/// final info = await FlutterUserAgent.load();
/// print(info.userAgent);
/// ```
abstract final class FlutterUserAgent {
  static UserAgentHostApi _hostApi = UserAgentHostApi();
  static UserAgentInfo? _cached;
  static Future<UserAgentInfo>? _inFlight;

  /// Incremented on every fetch and on [clearCache], so that a result which
  /// arrives after a newer fetch or after [clearCache] is not cached.
  static int _generation = 0;

  /// The result of the last successful [load], or `null` if nothing has been
  /// loaded yet or [clearCache] was called.
  static UserAgentInfo? get cached => _cached;

  /// Loads the user agents and device metadata from the native platform.
  ///
  /// The result is cached. Later calls return the cached value without a
  /// platform call, and concurrent calls share one platform call. Set
  /// [refresh] to `true` to always fetch fresh values.
  ///
  /// Throws a `PlatformException` if the native side fails or if the plugin
  /// is not available on the current platform (only Android and iOS are
  /// supported).
  static Future<UserAgentInfo> load({bool refresh = false}) {
    if (!refresh) {
      if (_cached case final cached?) {
        return Future.value(cached);
      }
      if (_inFlight case final inFlight?) {
        return inFlight;
      }
    }

    final generation = ++_generation;
    final future = _fetch(generation);
    _inFlight = future;
    return future.whenComplete(() {
      if (identical(_inFlight, future)) {
        _inFlight = null;
      }
    });
  }

  /// Clears the cached result. The next [load] fetches fresh values.
  static void clearCache() {
    _generation++;
    _cached = null;
    _inFlight = null;
  }

  /// Replaces the native API, for tests. Pass `null` to restore the default.
  ///
  /// Also clears the cache.
  @visibleForTesting
  static void debugSetHostApi(UserAgentHostApi? hostApi) {
    _hostApi = hostApi ?? UserAgentHostApi();
    clearCache();
  }

  static Future<UserAgentInfo> _fetch(int generation) async {
    final info = _toUserAgentInfo(await _hostApi.getUserAgentData());
    if (generation == _generation) {
      _cached = info;
    }
    return info;
  }

  static UserAgentInfo _toUserAgentInfo(UserAgentData data) {
    final platform = switch ((data.android, data.ios)) {
      (final AndroidPlatformData android?, null) => AndroidDetails(
        packageName: android.packageName,
        shortPackageName: android.shortPackageName,
        manufacturer: android.manufacturer,
        model: android.model,
        sdkInt: android.sdkInt,
      ),
      (null, final IosPlatformData ios?) => IosDetails(
        deviceIdentifier: ios.deviceIdentifier,
        darwinVersion: ios.darwinVersion,
        cfNetworkVersion: ios.cfNetworkVersion,
        isSimulator: ios.isSimulator,
      ),
      _ => throw StateError(
        'flutter_ua: the native side must report exactly one of Android or '
        'iOS platform data.',
      ),
    };

    return UserAgentInfo(
      userAgent: data.userAgent,
      webViewUserAgent: data.webViewUserAgent,
      packageUserAgent: data.packageUserAgent,
      systemName: data.systemName,
      systemVersion: data.systemVersion,
      applicationName: data.applicationName,
      applicationVersion: data.applicationVersion,
      buildNumber: data.buildNumber,
      deviceName: data.deviceName,
      platform: platform,
    );
  }
}
