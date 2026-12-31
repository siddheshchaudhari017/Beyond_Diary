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
  _PhoneSpeaker() {
    _voice
      ..setCompletionHandler(() => _ended(done: true))
      ..setCancelHandler(() => _ended(done: false))
      ..setErrorHandler((error) {
        // Browsers report what was stopped as an error, sometimes late.
        final stopped = error == 'interrupted' || error == 'canceled';
        if (!stopped || _quiet != null) _ended(done: false);
      });
  }

  final _voice = FlutterTts();
  Completer<bool>? _saying;
  bool _talking = false;

  /// Set while waiting for the voice to stop.
  Completer<void>? _quiet;

  void _ended({required bool done}) {
    _talking = false;
    if (_quiet case final quiet?) {
      _quiet = null;
      quiet.complete();
    } else {
      _saying?.complete(done);
      _saying = null;
    }
  }

  @override
  Future<bool> say(String text, String language) async {
    final saying = Completer<bool>();
    _saying?.complete(false);
    _saying = saying;
    try {
      await _silence();
      await _voice.setLanguage(language);
      await _voice.setSpeechRate(0.5);
      if (_saying == saying) {
        _talking = true;
        await _voice.speak(text);
      }
    } on Object {
      if (_saying == saying) _ended(done: false);
    }
    return saying.future;
  }

  @override
  Future<void> stop() async {
    _saying?.complete(false);
    _saying = null;
    try {
      await _silence();
    } on Object {
      // This device has no reading voice.
    }
  }

  /// Stops the voice and waits until it says so: on the website, words given
  /// before that are lost.
  Future<void> _silence() async {
    if (!_talking) return;
    final quiet = _quiet ??= Completer<void>();
    await _voice.stop();
    await quiet.future.timeout(
      const Duration(milliseconds: 500),
      onTimeout: () {
        if (_quiet == quiet) _ended(done: false);
      },
    );
  }
}
