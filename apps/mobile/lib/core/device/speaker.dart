import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum SpeakerVoice { female, male }

/// The phone's own reading voice. Nothing is sent anywhere. Replaced in tests.
abstract interface class Speaker {
  /// True when everything was said. False when it was stopped or failed.
  Future<bool> say(String text, String language, SpeakerVoice voice);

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
  List<Map<String, String>>? _known;
  bool _waited = false;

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
  Future<bool> say(String text, String language, SpeakerVoice voice) async {
    final saying = Completer<bool>();
    _saying?.complete(false);
    _saying = saying;
    try {
      await _silence();
      await _voice.setLanguage(language);
      await _choose(language, voice);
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

  /// Takes a voice of this kind when the device has one. Otherwise the only
  /// voice there is speaks higher or lower.
  Future<void> _choose(String language, SpeakerVoice kind) async {
    var voices = _known ??= await _voices();
    if (voices.isEmpty && !_waited) {
      _waited = true;
      // A browser collects its voices only after the first question.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      voices = _known = await _voices();
    }
    final found = chooseVoice(voices, language, kind);
    if (found != null) await _voice.setVoice(found);
    await _voice.setPitch(
      found != null
          ? 1
          : kind == SpeakerVoice.male
          ? 0.75
          : 1.25,
    );
  }

  Future<List<Map<String, String>>> _voices() async => [
    if (await _voice.getVoices case final List<Object?> all)
      for (final voice in all)
        if (voice is Map)
          {
            for (final key in const ['name', 'locale', 'gender'])
              if (voice[key] case final Object value) key: '$value',
          },
  ];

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

// Apple says which voice is a man or a woman. Everyone else only has names,
// and Android has codes.
const _women = {
  'female', 'woman', 'zira', 'aria', 'jenny', 'michelle', 'ana', 'ava', 'emma',
  'hazel', 'susan', 'libby', 'sonia', 'maisie', 'heera', 'neerja', 'swara',
  'kalpana', 'aarohi', 'samantha', 'karen', 'moira', 'tessa', 'veena', 'lekha',
  'victoria', 'fiona', 'allison', 'joanna', 'catherine', 'natasha', 'clara',
  // Google's voices without a name.
  'google us english', 'google हिन्दी', 'google मराठी',
  'sfg', 'iob', 'iog', 'tpc', 'tpf', 'hia', 'hic', 'cfn', 'mrf', 'ena', 'enc',
};
const _men = {
  'male',
  'man',
  'david',
  'mark',
  'guy',
  'christopher',
  'eric',
  'roger',
  'steffan',
  'andrew',
  'brian',
  'george',
  'ryan',
  'thomas',
  'ravi',
  'prabhat',
  'madhur',
  'hemant',
  'manohar',
  'alex',
  'daniel',
  'fred',
  'oliver',
  'rishi',
  'aaron',
  'tom',
  'matthew',
  'james',
  'william',
  'liam',
  'iol',
  'iom',
  'tpd',
  'hid',
  'hie',
  'end',
  'ene',
};

/// The best voice of one kind, or null when none is known to be of it.
Map<String, String>? chooseVoice(
  List<Map<String, String>> voices,
  String language,
  SpeakerVoice kind,
) {
  String code(String? locale) =>
      (locale ?? '').toLowerCase().replaceAll('_', '-');
  final wanted = code(language);
  final short = wanted.split('-').first;
  final (own, other) = kind == SpeakerVoice.male
      ? (_men, _women)
      : (_women, _men);
  bool named(Map<String, String> voice, Set<String> names) {
    final name = (voice['name'] ?? '').toLowerCase();
    final words = name.split(RegExp(r'[^\p{L}\p{M}]+', unicode: true)).toSet();
    return names.any(
      (known) =>
          known.contains(' ') ? name.startsWith(known) : words.contains(known),
    );
  }

  bool fits(Map<String, String> voice) => switch (voice['gender']) {
    'male' => kind == SpeakerVoice.male,
    'female' => kind == SpeakerVoice.female,
    _ => named(voice, own) && !named(voice, other),
  };

  final able = [
    for (final voice in voices)
      if (code(voice['locale']).split('-').first == short && fits(voice)) voice,
  ];
  final found =
      able.where((voice) => code(voice['locale']) == wanted).firstOrNull ??
      able.firstOrNull;
  return found == null
      ? null
      : {'name': found['name']!, 'locale': found['locale']!};
}
