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
    final first = speaker.say('one', 'en-US');
    await settle();
    await voice.finish();
    expect(await first, isTrue);

    final second = speaker.say('two', 'en-US');
    await settle();
    await voice.fail();
    expect(await second, isFalse);
  });

  test('new words replace the old ones and are not lost', () async {
    final first = speaker.say('one', 'en-US');
    await settle();
    final second = speaker.say('two', 'en-US');
    final third = speaker.say('three', 'en-US');
    expect(await first, isFalse);
    expect(await second, isFalse);
    await settle();
    expect(voice.said, ['one', 'three']);
    expect(voice.ignored, isEmpty);
    await voice.finish();
    expect(await third, isTrue);
  });

  test('can be stopped and started again', () async {
    final first = speaker.say('one', 'en-US');
    await settle();
    await speaker.stop();
    expect(await first, isFalse);
    final again = speaker.say('one', 'en-US');
    await settle();
    await voice.finish();
    expect(await again, isTrue);
  });

  test('does not wait forever for a voice that never answers', () async {
    voice.answersStop = false;
    unawaited(speaker.say('one', 'en-US'));
    await settle();
    await speaker.stop().timeout(const Duration(seconds: 2));
  });
}
