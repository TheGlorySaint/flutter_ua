// Runs against the real native implementation on a device, emulator or
// simulator:
//   cd example && flutter test integration_test

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ua/flutter_ua.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('load returns data from the native side', (tester) async {
    final info = await FlutterUserAgent.load();

    expect(info.userAgent, isNotEmpty);
    expect(info.packageUserAgent, endsWith(info.userAgent));
    expect(info.webViewUserAgent, startsWith('Mozilla/5.0'));
    expect(info.systemVersion, isNotEmpty);
    expect(info.applicationVersion, '1.0.0');
    expect(info.buildNumber, '1');
    expect(info.deviceName, isNotEmpty);

    switch (info.platform) {
      case AndroidDetails(:final packageName, :final sdkInt):
        expect(Platform.isAndroid, isTrue);
        expect(info.systemName, 'Android');
        expect(packageName, 'io.theglorysaint.flutter_ua_example');
        expect(sdkInt, greaterThanOrEqualTo(24));
        expect(info.userAgent, startsWith('Dalvik/'));
      case IosDetails(:final deviceIdentifier, :final darwinVersion):
        expect(Platform.isIOS, isTrue);
        expect(info.systemName, anyOf('iOS', 'iPadOS'));
        expect(deviceIdentifier, isNotEmpty);
        expect(info.userAgent, startsWith('CFNetwork/'));
        expect(info.userAgent, contains('Darwin/$darwinVersion'));
    }
  });

  testWidgets('load caches and refresh fetches again', (tester) async {
    final first = await FlutterUserAgent.load(refresh: true);
    final cached = await FlutterUserAgent.load();
    final refreshed = await FlutterUserAgent.load(refresh: true);

    expect(identical(first, cached), isTrue);
    expect(identical(first, refreshed), isFalse);
    expect(refreshed, first);
  });
}
