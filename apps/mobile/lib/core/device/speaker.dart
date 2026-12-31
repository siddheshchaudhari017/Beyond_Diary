import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// The phone's own reading voice. Nothing is sent anywhere. Replaced in tests.
abstract interface class Speaker {
  /// True when everything was said. False when it was stopped or failed.
  Future<bool> say(String text, String language);

  Future<void> stop();
}

final speakerProvider = Provider.autoDispose<Speaker>((ref) {
  final speaker = _PhoneSpeaker();
  ref.onDispose(speaker.stop);
  return speaker;
});

class _PhoneSpeaker implements Speaker {
  final _voice = FlutterTts();
  Completer<bool>? _saying;

  void _finish({required bool done}) {
    final saying = _saying;
    _saying = null;
    saying?.complete(done);
  }

  @override
  Future<bool> say(String text, String language) async {
    await stop();
    final saying = _saying = Completer<bool>();
    try {
      _voice
        ..setCompletionHandler(() => _finish(done: true))
        ..setErrorHandler((_) => _finish(done: false));
      await _voice.setLanguage(language);
      await _voice.setSpeechRate(0.5);
      if (_saying == saying) await _voice.speak(text);
    } on Object {
      if (_saying == saying) _finish(done: false);
    }
    return saying.future;
  }

  @override
  Future<void> stop() async {
    _finish(done: false);
    try {
      await _voice.stop();
    } on Object {
      // This device has no reading voice.
    }
  }
}
