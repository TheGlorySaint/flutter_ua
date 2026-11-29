import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ua/flutter_ua.dart';
// The generated Pigeon types are needed to fake the native side.
// ignore: implementation_imports
import 'package:flutter_ua/src/messages.g.dart';
import 'package:flutter_ua_example/main.dart';

class FakeUserAgentHostApi implements UserAgentHostApi {
  FakeUserAgentHostApi(this.respond);

  final Future<UserAgentData> Function() respond;

  @override
  Future<UserAgentData> getUserAgentData() => respond();

  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}

void main() {
  tearDown(() => FlutterUserAgent.debugSetHostApi(null));

  testWidgets('shows the device name and user agent', (tester) async {
    FlutterUserAgent.debugSetHostApi(
      FakeUserAgentHostApi(
        () async => UserAgentData(
          userAgent: 'CFNetwork/1 Darwin/27.0.0 (iPhone_18_Pro iOS/27.0)',
          webViewUserAgent: null,
          packageUserAgent: 'Runner/1.0.0.1 CFNetwork/1 Darwin/27.0.0',
          systemName: 'iOS',
          systemVersion: '27.0',
          applicationName: 'Runner',
          applicationVersion: '1.0.0',
          buildNumber: '1',
          deviceName: 'iPhone 18 Pro',
          android: null,
          ios: IosPlatformData(
            deviceIdentifier: 'iPhone19,2',
            darwinVersion: '27.0.0',
            cfNetworkVersion: '1',
            isSimulator: true,
          ),
        ),
      ),
    );

    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    expect(find.text('iPhone 18 Pro'), findsWidgets);
    expect(find.text('iOS Simulator'), findsOneWidget);
    expect(
      find.text('CFNetwork/1 Darwin/27.0.0 (iPhone_18_Pro iOS/27.0)'),
      findsOneWidget,
    );
  });

  testWidgets('shows an error when the native side fails', (tester) async {
    FlutterUserAgent.debugSetHostApi(
      FakeUserAgentHostApi(
        () async => throw PlatformException(code: 'native_error'),
      ),
    );

    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Failed to load the user agent'),
      findsOneWidget,
    );
  });
}
