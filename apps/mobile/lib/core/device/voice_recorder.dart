import 'package:beyond_diary/core/device/device_files.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

/// A finished recording on this device.
typedef VoiceNote = ({String path, String contentType, Duration length});

enum MicrophoneStart { recording, denied, failed }

/// The microphone. Replaced in tests.
abstract interface class VoiceRecorder {
  Future<MicrophoneStart> start();

  /// Loudness from 0 to 1, several times a second.
  Stream<double> get levels;

  /// True when something paused the recording, such as a phone call.
  Stream<bool> get paused;

  Future<void> pause();
  Future<void> resume();

  /// The recording, or null when there is none.
  Future<({String path, String contentType})?> stop();
  Future<void> dispose();
}

final voiceRecorderProvider = Provider<VoiceRecorder Function()>(
  (ref) => DeviceRecorder.new,
);

class DeviceRecorder implements VoiceRecorder {
  final _recorder = AudioRecorder();
  String _contentType = 'audio/mp4';

  /// Clear speech at about 0.5 MB a minute.
  static const _bitRate = 64000;

  @override
  Future<MicrophoneStart> start() async {
    try {
      if (!await _recorder.hasPermission()) return MicrophoneStart.denied;
      // Phones record AAC. Most browsers only record Opus.
      final opus =
          kIsWeb && await _recorder.isEncoderSupported(AudioEncoder.opus);
      _contentType = opus ? 'audio/webm' : 'audio/mp4';
      await _recorder.start(
        RecordConfig(
          encoder: opus ? AudioEncoder.opus : AudioEncoder.aacLc,
          bitRate: _bitRate,
          numChannels: 1,
          echoCancel: true,
          noiseSuppress: true,
        ),
        path: await newVoicePath(),
      );
      return MicrophoneStart.recording;
    } on Object {
      return MicrophoneStart.failed;
    }
  }

  /// Quiet rooms measure about -50 dB and close speech about -5 dB.
  @override
  Stream<double> get levels => _recorder
      .onAmplitudeChanged(const Duration(milliseconds: 100))
      .map((level) => ((level.current + 50) / 45).clamp(0, 1).toDouble());

  @override
  Stream<bool> get paused =>
      _recorder.onStateChanged().map((state) => state == RecordState.pause);

  @override
  Future<void> pause() => _recorder.pause();

  @override
  Future<void> resume() => _recorder.resume();

  @override
  Future<({String path, String contentType})?> stop() async {
    final path = await _recorder.stop();
    return path == null ? null : (path: path, contentType: _contentType);
  }

  @override
  Future<void> dispose() => _recorder.dispose();
}
