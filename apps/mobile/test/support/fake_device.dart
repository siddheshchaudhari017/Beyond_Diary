import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:beyond_diary/core/device/device_files.dart';
import 'package:beyond_diary/core/device/speaker.dart';
import 'package:beyond_diary/core/device/voice_recorder.dart';

/// A real 1 x 1 pixel PNG.
final onePixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
  '+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// A phone with a microphone, files and photos.
class FakeDevice extends DeviceFiles {
  final files = <String, Uint8List>{};
  Uint8List? photo = onePixel;
  MicrophoneStart microphone = MicrophoneStart.recording;
  late FakeRecorder recorder;
  int _recordings = 0;

  FakeRecorder newRecorder() => recorder = FakeRecorder(this);

  @override
  Future<Uint8List> read(String path) async => files[path]!;

  @override
  Future<bool> exists(String path) async => files.containsKey(path);

  @override
  Future<void> delete(String path) async => files.remove(path);

  @override
  Future<Uint8List?> pickPhoto({required bool camera}) async => photo;

  final shared = <String>[];
  final saved = <({String name, String type, Uint8List bytes})>[];
  final speaker = FakeSpeaker();

  @override
  Future<void> shareText(String text) async => shared.add(text);

  @override
  Future<void> saveFile(Uint8List bytes, String name, String type) async =>
      saved.add((name: name, type: type, bytes: bytes));
}

/// Says a line when the test calls [finish].
class FakeSpeaker implements Speaker {
  final said = <String>[];
  final voices = <SpeakerVoice>[];
  bool works = true;
  Completer<bool>? _saying;

  void finish({bool done = true}) {
    final saying = _saying;
    _saying = null;
    saying?.complete(done);
  }

  @override
  Future<bool> say(String text, String language, SpeakerVoice voice) async {
    said.add(text);
    voices.add(voice);
    if (!works) return false;
    return (_saying = Completer<bool>()).future;
  }

  @override
  Future<void> stop() async => finish(done: false);
}

class FakeRecorder implements VoiceRecorder {
  FakeRecorder(this._device);

  final FakeDevice _device;
  final sound = StreamController<double>.broadcast();
  final interruptions = StreamController<bool>.broadcast();
  final calls = <String>[];

  /// The phone ended the recording by itself.
  bool resumeFails = false;

  @override
  Stream<double> get levels => sound.stream;

  @override
  Stream<bool> get paused => interruptions.stream;

  @override
  Future<MicrophoneStart> start() async => _device.microphone;

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> resume() async {
    if (resumeFails) throw StateError('stopped');
    calls.add('resume');
  }

  @override
  Future<({String path, String contentType})?> stop() async {
    final path = 'voice-${_device._recordings++}.m4a';
    _device.files[path] = Uint8List.fromList([1, 2, 3]);
    return (path: path, contentType: 'audio/mp4');
  }

  @override
  Future<void> dispose() async => calls.add('dispose');
}
