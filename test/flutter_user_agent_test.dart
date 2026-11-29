import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ua/flutter_ua.dart';
import 'package:flutter_ua/src/messages.g.dart';

UserAgentData androidData({
  String systemVersion = '16',
  String model = 'Pixel 10',
}) => UserAgentData(
  userAgent: 'Dalvik/2.1.0 (Linux; U; Android $systemVersion; $model)',
  webViewUserAgent: 'Mozilla/5.0 (Linux; Android $systemVersion; $model; wv)',
  packageUserAgent:
      'example/1.0.0.42 Dalvik/2.1.0 (Linux; U; Android $systemVersion; $model)',
  systemName: 'Android',
  systemVersion: systemVersion,
  applicationName: 'Flutter UA Example',
  applicationVersion: '1.0.0',
  buildNumber: '42',
  deviceName: 'Google $model',
  android: AndroidPlatformData(
    packageName: 'io.theglorysaint.flutter_ua_example',
    shortPackageName: 'flutter_ua_example',
    manufacturer: 'Google',
    model: model,
    sdkInt: 36,
  ),
  ios: null,
);

UserAgentData iosData() => UserAgentData(
  userAgent: 'CFNetwork/3860.100.1 Darwin/27.0.0 (iPhone_18_Pro iOS/27.0)',
  webViewUserAgent: null,
  packageUserAgent: 'Runner/1.0.0.42 CFNetwork/3860.100.1 Darwin/27.0.0 (iPhone_18_Pro iOS/27.0)',
  systemName: 'iOS',
  systemVersion: '27.0',
  applicationName: 'Runner',
  applicationVersion: '1.0.0',
  buildNumber: '42',
  deviceName: 'iPhone 18 Pro',
  android: null,
  ios: IosPlatformData(
    deviceIdentifier: 'iPhone19,2',
    darwinVersion: '27.0.0',
    cfNetworkVersion: '3860.100.1',
    isSimulator: false,
  ),
);

/// Fake implementation of the Pigeon host API.
class FakeUserAgentHostApi implements UserAgentHostApi {
  FakeUserAgentHostApi(this.respond);

  /// Called for every platform call. May return a value or throw.
  Future<UserAgentData> Function() respond;
  int calls = 0;

  @override
  Future<UserAgentData> getUserAgentData() {
    calls++;
    return respond();
  }

  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeUserAgentHostApi api;

  setUp(() {
    api = FakeUserAgentHostApi(() async => androidData());
    FlutterUserAgent.debugSetHostApi(api);
  });

  tearDown(() => FlutterUserAgent.debugSetHostApi(null));

  group('load', () {
    test('maps Android data to typed values', () async {
      final info = await FlutterUserAgent.load();

      expect(info.userAgent, 'Dalvik/2.1.0 (Linux; U; Android 16; Pixel 10)');
      expect(
        info.webViewUserAgent,
        'Mozilla/5.0 (Linux; Android 16; Pixel 10; wv)',
      );
      expect(info.systemName, 'Android');
      expect(info.systemVersion, '16');
      expect(info.applicationName, 'Flutter UA Example');
      expect(info.applicationVersion, '1.0.0');
      expect(info.buildNumber, '42');
      expect(info.deviceName, 'Google Pixel 10');
      expect(
        info.platform,
        const AndroidDetails(
          packageName: 'io.theglorysaint.flutter_ua_example',
          shortPackageName: 'flutter_ua_example',
          manufacturer: 'Google',
          model: 'Pixel 10',
          sdkInt: 36,
        ),
      );
    });

    test('maps iOS data to typed values', () async {
      api.respond = () async => iosData();

      final info = await FlutterUserAgent.load();

      expect(info.deviceName, 'iPhone 18 Pro');
      expect(info.webViewUserAgent, isNull);
      final description = switch (info.platform) {
        AndroidDetails() => 'android',
        IosDetails(:final deviceIdentifier, :final isSimulator) =>
          '$deviceIdentifier simulator=$isSimulator',
      };
      expect(description, 'iPhone19,2 simulator=false');
    });

    test('caches the result', () async {
      final first = await FlutterUserAgent.load();
      final second = await FlutterUserAgent.load();

      expect(api.calls, 1);
      expect(identical(first, second), isTrue);
      expect(FlutterUserAgent.cached, same(first));
    });

    test('concurrent calls share one platform call', () async {
      final completer = Completer<UserAgentData>();
      api.respond = () => completer.future;

      final a = FlutterUserAgent.load();
      final b = FlutterUserAgent.load();
      completer.complete(androidData());

      expect(await a, await b);
      expect(api.calls, 1);
    });

    test('refresh fetches again and replaces the cache', () async {
      await FlutterUserAgent.load();
      api.respond = () async => androidData(systemVersion: '17');

      final refreshed = await FlutterUserAgent.load(refresh: true);

      expect(api.calls, 2);
      expect(refreshed.systemVersion, '17');
      expect(FlutterUserAgent.cached, same(refreshed));
    });

    test('an older in-flight result does not overwrite a newer one', () async {
      final slow = Completer<UserAgentData>();
      api.respond = () => slow.future;
      final older = FlutterUserAgent.load();

      api.respond = () async => androidData(systemVersion: '17');
      final newer = await FlutterUserAgent.load(refresh: true);
      slow.complete(androidData(systemVersion: '15'));
      await older;

      expect(FlutterUserAgent.cached, same(newer));
      expect(FlutterUserAgent.cached!.systemVersion, '17');
    });

    test(
      'propagates platform errors, caches nothing and allows a retry',
      () async {
        api.respond = () async =>
            throw PlatformException(code: 'native_error', message: 'boom');

        await expectLater(
          FlutterUserAgent.load(),
          throwsA(
            isA<PlatformException>().having(
              (e) => e.code,
              'code',
              'native_error',
            ),
          ),
        );
        expect(FlutterUserAgent.cached, isNull);

        api.respond = () async => androidData();
        final info = await FlutterUserAgent.load();
        expect(info.systemName, 'Android');
        expect(api.calls, 2);
      },
    );

    test('rejects data without platform details', () async {
      api.respond = () async => androidData()..android = null;

      await expectLater(FlutterUserAgent.load(), throwsStateError);
      expect(FlutterUserAgent.cached, isNull);
    });

    test('rejects data with both platform details', () async {
      api.respond = () async => androidData()..ios = iosData().ios;

      await expectLater(FlutterUserAgent.load(), throwsStateError);
    });
  });

  group('clearCache', () {
    test('forces the next load to fetch again', () async {
      await FlutterUserAgent.load();
      FlutterUserAgent.clearCache();

      expect(FlutterUserAgent.cached, isNull);
      await FlutterUserAgent.load();
      expect(api.calls, 2);
    });

    test('a result arriving after clearCache is not cached', () async {
      final completer = Completer<UserAgentData>();
      api.respond = () => completer.future;
      final pending = FlutterUserAgent.load();

      FlutterUserAgent.clearCache();
      completer.complete(androidData());
      await pending;

      expect(FlutterUserAgent.cached, isNull);
    });
  });

  group('UserAgentInfo', () {
    test('toMap flattens the platform details', () async {
      final info = await FlutterUserAgent.load();

      expect(info.toMap(), {
        'userAgent': 'Dalvik/2.1.0 (Linux; U; Android 16; Pixel 10)',
        'webViewUserAgent': 'Mozilla/5.0 (Linux; Android 16; Pixel 10; wv)',
        'packageUserAgent':
            'example/1.0.0.42 Dalvik/2.1.0 (Linux; U; Android 16; Pixel 10)',
        'systemName': 'Android',
        'systemVersion': '16',
        'applicationName': 'Flutter UA Example',
        'applicationVersion': '1.0.0',
        'buildNumber': '42',
        'deviceName': 'Google Pixel 10',
        'packageName': 'io.theglorysaint.flutter_ua_example',
        'shortPackageName': 'flutter_ua_example',
        'manufacturer': 'Google',
        'model': 'Pixel 10',
        'sdkInt': 36,
      });
    });

    test('has value equality', () async {
      final a = await FlutterUserAgent.load();
      final b = await FlutterUserAgent.load(refresh: true);

      expect(identical(a, b), isFalse);
      expect(a, b);
      expect(a.hashCode, b.hashCode);

      api.respond = () async => androidData(model: 'Pixel 11');
      final c = await FlutterUserAgent.load(refresh: true);
      expect(a, isNot(c));
      expect(a.platform, isNot(c.platform));
    });
  });

  group('platform channel', () {
    const channelName =
        'dev.flutter.pigeon.flutter_ua.UserAgentHostApi.getUserAgentData';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = BasicMessageChannel<Object?>(
      channelName,
      UserAgentHostApi.pigeonChannelCodec,
    );

    setUp(() => FlutterUserAgent.debugSetHostApi(null));
    tearDown(() => messenger.setMockDecodedMessageHandler(channel, null));

    test('decodes a native reply through the generated codec', () async {
      messenger.setMockDecodedMessageHandler<Object?>(
        channel,
        (_) async => <Object?>[iosData()],
      );

      final info = await FlutterUserAgent.load();

      expect(info.deviceName, 'iPhone 18 Pro');
      expect(info.platform, isA<IosDetails>());
    });

    test('surfaces native errors as PlatformException', () async {
      messenger.setMockDecodedMessageHandler<Object?>(
        channel,
        (_) async => <Object?>['native_error', 'boom', null],
      );

      await expectLater(
        FlutterUserAgent.load(),
        throwsA(
          isA<PlatformException>().having(
            (e) => e.code,
            'code',
            'native_error',
          ),
        ),
      );
    });

    test('throws when no native implementation is registered', () async {
      await expectLater(
        FlutterUserAgent.load(),
        throwsA(
          isA<PlatformException>().having(
            (e) => e.code,
            'code',
            'channel-error',
          ),
        ),
      );
    });
  });
}
