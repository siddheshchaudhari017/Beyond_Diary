import 'dart:async';

import 'package:beyond_diary/core/device/speaker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Behaves like the plugin in a browser: new words are ignored until the old
/// ones have reported, a little later, that they were interrupted.
class _BrowserVoice {
  _BrowserVoice(this._messenger) {
    _messenger.setMockMethodCallHandler(_channel, (call) async {
      switch (call.method) {
        case 'getVoices':
          return [
            {'name': 'Microsoft David', 'locale': 'en-US'},
            {'name': 'Microsoft Zira', 'locale': 'en-US'},
          ];
        case 'setVoice':
          chosen.add((call.arguments as Map<Object?, Object?>)['name']);
        case 'speak':
          final words = (call.arguments as Object?).toString();
          if (_speaking) {
            ignored.add(words);
          } else {
            _speaking = true;
            said.add(words);
          }
        case 'stop' when _speaking && answersStop:
          Timer(const Duration(milliseconds: 60), () {
            _speaking = false;
            unawaited(_tell('speak.onError', 'interrupted'));
          });
      }
      return 1;
    });
  }

  static const _channel = MethodChannel('flutter_tts');
  final TestDefaultBinaryMessenger _messenger;
  final said = <String>[];
  final ignored = <String>[];
  final chosen = <Object?>[];
  bool answersStop = true;
  bool _speaking = false;

  Future<void> _tell(String method, [Object? argument]) =>
      _messenger.handlePlatformMessage(
        _channel.name,
        _channel.codec.encodeMethodCall(MethodCall(method, argument)),
        (_) {},
      );

  Future<void> finish() {
    _speaking = false;
    return _tell('speak.onComplete');
  }

  Future<void> fail() {
    _speaking = false;
    return _tell('speak.onError', 'synthesis-failed');
  }
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late _BrowserVoice voice;
  late Speaker speaker;

  setUp(() {
    voice = _BrowserVoice(binding.defaultBinaryMessenger);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    speaker = container.listen(speakerProvider, (_, _) {}).read();
  });

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 120));

  test('says words to the end, and reports a failure', () async {
    final first = speaker.say('one', 'en-US', SpeakerVoice.female);
    await settle();
    await voice.finish();
    expect(await first, isTrue);
    expect(voice.chosen, ['Microsoft Zira']);

    final second = speaker.say('two', 'en-US', SpeakerVoice.female);
    await settle();
    await voice.fail();
    expect(await second, isFalse);
  });

  test('new words replace the old ones and are not lost', () async {
    final first = speaker.say('one', 'en-US', SpeakerVoice.female);
    await settle();
    final second = speaker.say('two', 'en-US', SpeakerVoice.female);
    final third = speaker.say('three', 'en-US', SpeakerVoice.female);
    expect(await first, isFalse);
    expect(await second, isFalse);
    await settle();
    expect(voice.said, ['one', 'three']);
    expect(voice.ignored, isEmpty);
    await voice.finish();
    expect(await third, isTrue);
  });

  test('can be stopped and started again', () async {
    final first = speaker.say('one', 'en-US', SpeakerVoice.female);
    await settle();
    await speaker.stop();
    expect(await first, isFalse);
    final again = speaker.say('one', 'en-US', SpeakerVoice.female);
    await settle();
    await voice.finish();
    expect(await again, isTrue);
  });

  test('does not wait forever for a voice that never answers', () async {
    voice.answersStop = false;
    unawaited(speaker.say('one', 'en-US', SpeakerVoice.female));
    await settle();
    await speaker.stop().timeout(const Duration(seconds: 2));
  });

  group('chooses a voice that fits', () {
    List<Map<String, String>> voices(List<(String, String)> all) => [
      for (final (name, locale) in all) {'name': name, 'locale': locale},
    ];
    String? chosen(
      List<(String, String)> all,
      SpeakerVoice kind, [
      String language = 'en-US',
    ]) => chooseVoice(voices(all), language, kind)?['name'];

    test('on Windows, in Chrome and in Edge', () {
      const all = [
        ('Microsoft David - English (United States)', 'en-US'),
        ('Microsoft Zira - English (United States)', 'en-US'),
        ('Google UK English Female', 'en-GB'),
        ('Google UK English Male', 'en-GB'),
      ];
      expect(chosen(all, SpeakerVoice.female), contains('Zira'));
      expect(chosen(all, SpeakerVoice.male), contains('David'));
      expect(chosen(all, SpeakerVoice.male, 'en-GB'), endsWith('English Male'));
      expect(chosen(all.sublist(2), SpeakerVoice.female), endsWith('Female'));
    });

    test('on Android and on Apple devices', () {
      const android = [
        ('en-us-x-iol-local', 'en-US'),
        ('en-us-x-sfg-network', 'en-US'),
        ('hi-in-x-hid-local', 'hi-IN'),
      ];
      expect(chosen(android, SpeakerVoice.female), contains('sfg'));
      expect(chosen(android, SpeakerVoice.male), contains('iol'));
      expect(chosen(android, SpeakerVoice.male, 'hi'), contains('hid'));
      expect(
        chooseVoice(
          [
            {'name': 'Nora', 'locale': 'en-US', 'gender': 'female'},
            {'name': 'Arthur', 'locale': 'en-GB', 'gender': 'male'},
          ],
          'en-US',
          SpeakerVoice.male,
        ),
        {'name': 'Arthur', 'locale': 'en-GB'},
      );
    });

    test('and takes none when it is not sure', () {
      expect(chosen([('Robot', 'en-US')], SpeakerVoice.male), isNull);
      expect(
        chosen([('Microsoft David', 'en-US')], SpeakerVoice.male, 'mr'),
        isNull,
      );
    });
  });
}
