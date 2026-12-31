import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:beyond_diary/core/device/device_files.dart';
import 'package:beyond_diary/core/device/voice_recorder.dart';
import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/auth/application/auth_controller.dart';
import 'package:beyond_diary/features/journal/diary_options.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The guided questions of board screen 4. The names are the server's codes.
enum Prompt { smile, toughest, learned }

/// What the user has said or typed and not saved yet.
class Draft {
  const Draft({
    this.text = '',
    this.answers = const {},
    this.voice,
    this.uploadedKey,
  });

  factory Draft.fromJson(Map<String, dynamic> json) => Draft(
    text: json['text'] as String,
    answers: {
      for (final prompt in Prompt.values)
        if ((json['answers'] as Map<String, dynamic>)[prompt.name]
            case final String answer)
          prompt: answer,
    },
    voice: switch (json['voice']) {
      {
        'path': final String path,
        'type': final String type,
        'seconds': final int seconds,
      } =>
        (path: path, contentType: type, length: Duration(seconds: seconds)),
      _ => null,
    },
  );

  final String text;
  final Map<Prompt, String> answers;
  final VoiceNote? voice;

  /// Set once the recording is on the server, so trying again is quick.
  final String? uploadedKey;

  bool get isBlank =>
      voice == null &&
      text.trim().isEmpty &&
      answers.values.every((answer) => answer.trim().isEmpty);

  Map<String, Object?> toJson() => {
    'text': text,
    'answers': {for (final e in answers.entries) e.key.name: e.value},
    if (voice case final voice?)
      'voice': {
        'path': voice.path,
        'type': voice.contentType,
        'seconds': voice.length.inSeconds,
      },
  };
}

final draftProvider = AsyncNotifierProvider<DraftController, Draft>(
  DraftController.new,
);

/// Keeps unsaved words in the phone's encrypted storage, so closing the app or
/// losing the connection loses nothing.
class DraftController extends AsyncNotifier<Draft> {
  static const _storage = FlutterSecureStorage();
  Timer? _timer;

  String get _key => 'draft.${ref.read(apiClientProvider).userId}';

  @override
  Future<Draft> build() async {
    ref.watch(authControllerProvider);
    ref.onDispose(() => _timer?.cancel());
    try {
      final saved = await _storage.read(key: _key);
      if (saved == null) return const Draft();
      final draft = Draft.fromJson(jsonDecode(saved) as Map<String, dynamic>);
      final voice = draft.voice;
      if (voice == null) return draft;
      if (await ref.read(deviceFilesProvider).exists(voice.path)) return draft;
      return Draft(text: draft.text, answers: draft.answers);
    } on Object {
      return const Draft();
    }
  }

  /// Shown at once and written shortly after the last key press.
  void write({String? text, Map<Prompt, String>? answers}) {
    final now = state.value ?? const Draft();
    state = AsyncData(
      Draft(
        text: text ?? now.text,
        answers: answers ?? now.answers,
        voice: now.voice,
        uploadedKey: now.uploadedKey,
      ),
    );
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), () => unawaited(keep()));
  }

  Future<void> keep() async {
    _timer?.cancel();
    final draft = state.value;
    if (draft == null) return;
    try {
      if (draft.isBlank) {
        await _storage.delete(key: _key);
      } else {
        await _storage.write(key: _key, value: jsonEncode(draft.toJson()));
      }
    } on Object {
      // Still in memory; the user can go on.
    }
  }

  /// Replaces an earlier recording. Typed words stay.
  Future<void> addVoice(VoiceNote voice) async {
    final now = await future;
    state = AsyncData(
      Draft(text: now.text, answers: now.answers, voice: voice),
    );
    await keep();
    await _deleteFile(now.voice);
  }

  void uploaded(String? key) {
    final now = state.requireValue;
    state = AsyncData(
      Draft(
        text: now.text,
        answers: now.answers,
        voice: now.voice,
        uploadedKey: key,
      ),
    );
  }

  /// Forgets only the recording, to type instead.
  Future<void> dropVoice() async {
    final now = await future;
    state = AsyncData(Draft(text: now.text, answers: now.answers));
    await keep();
    await _deleteFile(now.voice);
  }

  Future<void> clear() async {
    final voice = state.value?.voice;
    state = const AsyncData(Draft());
    await keep();
    await _deleteFile(voice);
  }

  Future<void> _deleteFile(VoiceNote? voice) async {
    if (voice == null) return;
    try {
      await ref.read(deviceFilesProvider).delete(voice.path);
    } on Object {
      // Only takes a little space in the app's private folder.
    }
  }
}

class EntryPreview {
  EntryPreview.fromJson(Map<String, dynamic> json)
    : id = json['previewId'] as String,
      original = json['rawText'] as String,
      text = json['refinedText'] as String,
      feeling = Feeling.from(json['mood']),
      category = Category.from(json['category']),
      milestone = json['isMilestone'] == true
          ? json['milestoneTitle'] as String?
          : null,
      fallback = json['fallback'] as bool;

  final String id;
  final String original;
  final String text;
  final Feeling? feeling;
  final Category? category;

  /// A big moment found in the words, named by its title.
  final String? milestone;

  /// The AI could not help, so the text is exactly what the user wrote.
  final bool fallback;
}

/// What a saved entry earned.
class SavedEntry {
  SavedEntry.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      xp = _rewards(json)['xp'] as int,
      streak = _rewards(json)['streak'] as int,
      streakGrew = _rewards(json)['streakGrew'] as bool,
      newLevel = _rewards(json)['levelUp'] as bool
          ? _rewards(json)['level'] as int
          : null,
      badges = [
        for (final badge in _rewards(json)['badges'] as List<dynamic>)
          (badge as Map<String, dynamic>)['name'] as String,
      ];

  static Map<String, dynamic> _rewards(Map<String, dynamic> json) =>
      json['rewards'] as Map<String, dynamic>;

  final String id;
  final int xp;
  final int streak;
  final bool streakGrew;
  final int? newLevel;
  final List<String> badges;
}

final captureProvider = Provider<CaptureRepository>(CaptureRepository.new);

class CaptureRepository {
  CaptureRepository(this._ref);

  final Ref _ref;

  ApiClient get _api => _ref.read(apiClientProvider);

  /// Asks the server what it understood. Nothing is saved in the diary.
  Future<EntryPreview> preview() async {
    final draft = await _ref.read(draftProvider.future);
    final voice = draft.voice;
    if (voice == null) {
      return EntryPreview.fromJson(
        await _api.postSlow('entries/preview', {
          'inputType': 'text',
          'text': draft.text.trim(),
          'prompts': {
            for (final e in draft.answers.entries)
              if (e.value.trim().isNotEmpty) e.key.name: e.value.trim(),
          },
        }),
      );
    }
    Future<EntryPreview> ask(String key) async => EntryPreview.fromJson(
      await _api.postSlow('entries/preview', {
        'inputType': 'voice',
        'audioObjectKey': key,
      }),
    );
    if (draft.uploadedKey case final key?) {
      try {
        return await ask(key);
      } on ApiException catch (error) {
        // The server removes unused recordings after a while.
        if (error.code != ApiException.notFound) rethrow;
      }
    }
    final bytes = await _ref.read(deviceFilesProvider).read(voice.path);
    final file = await upload('entry_audio', bytes, voice.contentType);
    _ref.read(draftProvider.notifier).uploaded(file.key);
    return ask(file.key);
  }

  Future<({String id, String key})> upload(
    String purpose,
    Uint8List bytes,
    String contentType,
  ) async {
    final signed = await _api.post('media/sign-upload', {
      'purpose': purpose,
      'contentType': contentType,
      'byteSize': bytes.length,
    });
    await _api.upload(signed['uploadUrl'] as String, bytes, contentType);
    final id = signed['mediaId'] as String;
    await _api.postSlow('media/confirm', {'mediaId': id});
    return (id: id, key: signed['objectKey'] as String);
  }

  /// Null when an earlier try had already saved it and only the answer was
  /// lost.
  Future<SavedEntry?> save(Map<String, Object?> body) async {
    SavedEntry? saved;
    try {
      saved = SavedEntry.fromJson(await _api.post('entries', body));
    } on ApiException catch (error) {
      if (error.code != ApiException.conflict) rethrow;
    }
    _ref.read(diaryChangesProvider.notifier).changed();
    await _ref.read(draftProvider.notifier).clear();
    return saved;
  }
}

/// Made once each time the preview page opens.
final previewProvider = FutureProvider.autoDispose<EntryPreview>(
  (ref) => ref.watch(captureProvider).preview(),
);
