import 'package:expressive_wear_os/expressive_wear_os_pigeon.dart';
import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _UnimplementedPlatform extends ExpressiveWearOsPlatform;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ExpressiveWearOsPlatform base methods throw UnimplementedError', () {
    final platform = _UnimplementedPlatform();
    expect(platform.getPlatformVersion, throwsUnimplementedError);
    expect(() => platform.rotaryScrollEvents, throwsUnimplementedError);
    expect(platform.performRotaryHaptic, throwsUnimplementedError);
    expect(
      () => platform.performHaptic(type: ExpressiveHapticType.clockTick),
      throwsUnimplementedError,
    );
  });

  test('getPlatformVersion', () async {
    final api = FakeExpressiveWearOsPluginApi(platformVersion: '42');
    final plugin = PigeonExpressiveWearOs(api: api);

    expect(await plugin.getPlatformVersion(), '42');
  });

  test(
    'performRotaryHaptic forwards haptic type and handles exceptions',
    () async {
      final api = FakeExpressiveWearOsPluginApi(platformVersion: '42');
      final plugin = PigeonExpressiveWearOs(api: api);

      await plugin.performRotaryHaptic(type: ExpressiveRotaryHapticType.limit);
      expect(api.lastHapticType, ExpressiveRotaryHapticType.limit);

      final throwingPlatformApi = _ThrowingApi(
        PlatformException(code: 'ERR', message: 'fail'),
      );
      await PigeonExpressiveWearOs(api: throwingPlatformApi)
          .performRotaryHaptic();

      final missingPluginApi = _ThrowingApi(MissingPluginException());
      await PigeonExpressiveWearOs(api: missingPluginApi).performRotaryHaptic();
    },
  );

  test('performHaptic forwards haptic type and handles exceptions', () async {
    final api = FakeExpressiveWearOsPluginApi(platformVersion: '42');
    final plugin = PigeonExpressiveWearOs(api: api);

    await plugin.performHaptic(type: ExpressiveHapticType.toggleOn);
    expect(api.lastUiHapticType, ExpressiveHapticType.toggleOn);

    final throwingPlatformApi = _ThrowingApi(
      PlatformException(code: 'ERR', message: 'fail'),
    );
    await PigeonExpressiveWearOs(api: throwingPlatformApi)
        .performHaptic(type: ExpressiveHapticType.clockTick);

    final missingPluginApi = _ThrowingApi(MissingPluginException());
    await PigeonExpressiveWearOs(api: missingPluginApi)
        .performHaptic(type: ExpressiveHapticType.clockTick);
  });

  test('rotaryScrollEvents maps EventChannel numbers to doubles', () async {
    const channelName = 'expressive_wear_os/rotary_test';
    const eventChannel = EventChannel(channelName);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockStreamHandler(
            eventChannel,
            MockStreamHandler.inline(
              onListen: (args, events) {
                events
                  ..success(12)
                  ..success(-4.5)
                  ..endOfStream();
              },
            ),
          );
    addTearDown(() => messenger.setMockStreamHandler(eventChannel, null));

    final plugin = PigeonExpressiveWearOs(
      api: FakeExpressiveWearOsPluginApi(platformVersion: '1'),
      rotaryEventChannel: eventChannel,
    );

    final items = await plugin.rotaryScrollEvents.toList();
    expect(items, [12.0, -4.5]);
  });

  test(
    'ExpressiveWearOsPluginApi Pigeon codec round-trips over channel',
    () async {
      const suffix = 'test';
      const versionCh =
          'dev.flutter.pigeon.expressive_wear_os.'
          'ExpressiveWearOsPluginApi.getPlatformVersion.$suffix';
      const hapticCh =
          'dev.flutter.pigeon.expressive_wear_os.'
          'ExpressiveWearOsPluginApi.performRotaryHaptic.$suffix';
      const codec = ExpressiveWearOsPluginApi.pigeonChannelCodec;

      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            ..setMockMessageHandler(
              versionCh,
              (message) async => codec.encodeMessage(<Object?>['Android 14']),
            )
            ..setMockMessageHandler(hapticCh, (message) async {
              final decoded = codec.decodeMessage(message) as List<Object?>?;
              expect(decoded?.first, ExpressiveRotaryHapticType.axisTick);
              return codec.encodeMessage(<Object?>[]);
            });
      addTearDown(() {
        messenger
          ..setMockMessageHandler(versionCh, null)
          ..setMockMessageHandler(hapticCh, null);
      });

      final api = ExpressiveWearOsPluginApi(
        binaryMessenger: messenger,
        messageChannelSuffix: suffix,
      );
      expect(await api.getPlatformVersion(), 'Android 14');
      await api.performRotaryHaptic(ExpressiveRotaryHapticType.axisTick);
    },
  );

  test(
    'ExpressiveWearOsPluginApi surfaces channel, host, and null errors',
    () async {
      const suffix = 'err';
      const versionCh =
          'dev.flutter.pigeon.expressive_wear_os.'
          'ExpressiveWearOsPluginApi.getPlatformVersion.$suffix';
      const codec = ExpressiveWearOsPluginApi.pigeonChannelCodec;
      final api = ExpressiveWearOsPluginApi(messageChannelSuffix: suffix);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

      // 1. replyList == null -> channel-error
      await expectLater(
        api.getPlatformVersion(),
        throwsA(
          isA<PlatformException>().having(
            (e) => e.code,
            'code',
            'channel-error',
          ),
        ),
      );

      // 2. replyList.length > 1 -> host error details
      messenger.setMockDecodedMessageHandler<Object?>(
        const BasicMessageChannel<Object?>(versionCh, codec),
        (_) async => <Object?>['E_HOST', 'boom', 'details'],
      );
      await expectLater(
        api.getPlatformVersion(),
        throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', 'E_HOST'),
        ),
      );

      // 3. !isNullValid && replyList[0] == null -> null-error
      messenger.setMockDecodedMessageHandler<Object?>(
        const BasicMessageChannel<Object?>(versionCh, codec),
        (_) async => <Object?>[null],
      );
      await expectLater(
        api.getPlatformVersion(),
        throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', 'null-error'),
        ),
      );

      messenger.setMockDecodedMessageHandler<Object?>(
        const BasicMessageChannel<Object?>(versionCh, codec),
        null,
      );
    },
  );
}

class _ThrowingApi implements ExpressiveWearOsPluginApi {
  const new(this.error);

  final Object error;

  @override
  Future<String> getPlatformVersion() => Future<String>.error(error);

  @override
  Future<void> performRotaryHaptic(ExpressiveRotaryHapticType type) =>
      Future<void>.error(error);

  @override
  Future<void> performHaptic(ExpressiveHapticType type) =>
      Future<void>.error(error);

  @override
  // Required by the generated Pigeon API interface.
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // Required by the generated Pigeon API interface.
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}

/// Fake implementation of the Pigeon API that provides a pre-set response.
class FakeExpressiveWearOsPluginApi implements ExpressiveWearOsPluginApi {
  new({required this.platformVersion});

  final String platformVersion;
  ExpressiveRotaryHapticType? lastHapticType;
  ExpressiveHapticType? lastUiHapticType;

  @override
  Future<String> getPlatformVersion() async {
    return platformVersion;
  }

  @override
  Future<void> performRotaryHaptic(ExpressiveRotaryHapticType type) async {
    lastHapticType = type;
  }

  @override
  Future<void> performHaptic(ExpressiveHapticType type) async {
    lastUiHapticType = type;
  }

  @override
  // Required by the generated Pigeon API interface.
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // Required by the generated Pigeon API interface.
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}
