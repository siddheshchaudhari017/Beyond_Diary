import 'dart:async';

import 'package:beyond_diary/app/router.dart';
import 'package:beyond_diary/core/design/app_icons.dart';
import 'package:beyond_diary/core/design/app_tokens.dart';
import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/core/design/components/app_notice.dart';
import 'package:beyond_diary/core/design/components/app_page.dart';
import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/device/voice_recorder.dart';
import 'package:beyond_diary/features/capture/capture.dart';
import 'package:beyond_diary/features/capture/capture_views.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _Phase { starting, recording, paused, finishing, denied, failed }

/// Records the user's voice. Nothing is lost when a call comes in or the user
/// opens another app: the recording waits and can go on.
class VoicePage extends ConsumerStatefulWidget {
  const VoicePage({super.key});

  /// Keeps the file well below the server's limit.
  static const longest = Duration(minutes: 20);

  @override
  ConsumerState<VoicePage> createState() => _VoicePageState();
}

class _VoicePageState extends ConsumerState<VoicePage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final VoiceRecorder _recorder = ref.read(voiceRecorderProvider)();
  late final Ticker _ticker = createTicker(_tick);
  final _listening = <StreamSubscription<void>>[];
  final _levels = List.filled(16, 0.0, growable: true);

  _Phase _phase = _Phase.starting;

  /// Recorded before the last pause.
  Duration _before = Duration.zero;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Phones silence the microphone of an app in the background. A browser tab
    // may go on.
    if (!kIsWeb && state == AppLifecycleState.paused) unawaited(_pause());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final subscription in _listening) {
      unawaited(subscription.cancel());
    }
    _ticker.dispose();
    unawaited(_recorder.dispose());
    super.dispose();
  }

  void _tick(Duration sinceResume) {
    final elapsed = _before + sinceResume;
    if (elapsed.inSeconds != _elapsed.inSeconds) {
      setState(() => _elapsed = elapsed);
    } else {
      _elapsed = elapsed;
    }
    if (elapsed >= VoicePage.longest) {
      showAppMessage(context, AppLocalizations.of(context).recordingLimit);
      unawaited(_finish());
    }
  }

  Future<void> _start() async {
    if (_phase != _Phase.starting) setState(() => _phase = _Phase.starting);
    final result = await _recorder.start();
    if (!mounted) return;
    if (result != MicrophoneStart.recording) {
      setState(
        () => _phase = result == MicrophoneStart.denied
            ? _Phase.denied
            : _Phase.failed,
      );
      return;
    }
    _listening
      ..add(
        _recorder.levels.listen((level) {
          if (_phase != _Phase.recording) return;
          setState(
            () => _levels
              ..removeAt(0)
              ..add(level),
          );
        }),
      )
      ..add(
        _recorder.paused.listen((paused) {
          if (paused && _phase == _Phase.recording) _showPaused();
        }),
      );
    setState(() => _phase = _Phase.recording);
    unawaited(_ticker.start());
    unawaited(HapticFeedback.mediumImpact());
  }

  void _showPaused() {
    _before = _elapsed;
    _ticker.stop();
    setState(() => _phase = _Phase.paused);
  }

  Future<void> _pause() async {
    if (_phase != _Phase.recording) return;
    _showPaused();
    await _recorder.pause();
  }

  Future<void> _resume() async {
    try {
      await _recorder.resume();
    } on Object {
      // The phone ended the recording meanwhile. Keep what there is.
      return _finish();
    }
    if (!mounted) return;
    setState(() => _phase = _Phase.recording);
    unawaited(_ticker.start());
  }

  Future<void> _finish() async {
    if (_phase == _Phase.finishing) return;
    _ticker.stop();
    setState(() => _phase = _Phase.finishing);
    unawaited(HapticFeedback.mediumImpact());
    ({String path, String contentType})? file;
    try {
      file = await _recorder.stop();
    } on Object {
      file = null;
    }
    if (!mounted) return;
    if (file == null) {
      setState(() => _phase = _Phase.failed);
      return;
    }
    await ref.read(draftProvider.notifier).addVoice((
      path: file.path,
      contentType: file.contentType,
      length: _elapsed,
    ));
    if (mounted) context.pushReplacement(AppRoutes.capturePreview);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (_phase) {
      _Phase.starting || _Phase.finishing => const AppPage(
        actions: [],
        children: [AppStatusView.loading()],
      ),
      _Phase.recording || _Phase.paused => RecordingView(
        elapsed: _elapsed,
        levels: _levels,
        onStop: () => unawaited(_finish()),
        onPause: () => unawaited(_pause()),
        onResume: _phase == _Phase.paused ? () => unawaited(_resume()) : null,
      ),
      _Phase.denied || _Phase.failed => AppPage(
        actions: const [],
        children: [
          AppStatusView.empty(
            icon: AppIcons.microphoneOff,
            title: _phase == _Phase.denied
                ? l10n.micDeniedTitle
                : l10n.micFailedTitle,
            body: _phase == _Phase.denied
                ? l10n.micDeniedBody
                : l10n.micFailedBody,
            actionLabel: l10n.typeInstead,
            onAction: () {
              context.pushReplacement(AppRoutes.captureText);
              return null;
            },
          ),
          AppButton(
            label: l10n.actionRetry,
            style: AppButtonStyle.text,
            onPressed: _start,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    };
  }
}
