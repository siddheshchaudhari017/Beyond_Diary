import 'dart:async';

import 'package:beyond_diary/core/device/voice_recorder.dart';
import 'package:beyond_diary/core/design/app_theme.dart';
import 'package:beyond_diary/features/capture/capture_views.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_api.dart';
import '../../support/fake_device.dart';
import '../../support/harness.dart';

void main() {
  late FakeApi api;
  late FakeDevice device;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = FakeApi();
    device = FakeDevice();
  });

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pumpAndSettle();
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Future<void> openCapture(WidgetTester tester, {bool? signedIn = true}) async {
    setScreen(tester, const Size(390, 844));
    await pumpApp(tester, api: api, device: device, signedIn: signedIn);
    await tap(tester, find.byTooltip('Add entry'));
  }

  Future<void> openWriting(WidgetTester tester) async {
    await openCapture(tester);
    await tap(tester, find.text('Speak or type'));
    await tap(tester, find.text('Type'));
  }

  /// The microphone keeps moving, so its page never settles.
  Future<void> step(WidgetTester tester, [int milliseconds = 600]) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(Duration(milliseconds: milliseconds ~/ 3));
    }
  }

  Future<void> startSpeaking(WidgetTester tester) async {
    await openCapture(tester);
    await tap(tester, find.text('Speak or type'));
    await tester.tap(find.text('Speak'));
    await step(tester);
  }

  final day = find.widgetWithText(TextFormField, 'Your day in your own words');

  testWidgets('typing, checking and saving an entry (TC-05, TC-07)', (
    tester,
  ) async {
    await openWriting(tester);
    await tester.enterText(day, 'had tea with rohan');
    await tap(tester, find.text('Did you learn something new?'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Did you learn something new?'),
      'patience',
    );
    await tap(tester, find.text('See preview'));
    expect(api.sent('entries/preview').single.body, {
      'inputType': 'text',
      'text': 'had tea with rohan',
      'prompts': {'learned': 'patience'},
    });
    expect(find.text('Preview your entry'), findsOneWidget);
    expect(api.sent('entries').where((r) => r.method == 'POST'), isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your entry'),
      'Tea with Rohan.',
    );
    await tap(tester, find.text('Calm'));
    await tap(tester, find.text('Grateful'));
    await tap(tester, find.byType(Switch).first);
    await tap(tester, find.text('Save entry'));
    expect(api.sent('entries').singleWhere((r) => r.method == 'POST').body, {
      'previewId': 'preview-1',
      'refinedText': 'Tea with Rohan.',
      'mood': 'grateful',
      'category': 'friends',
      'isBookmarked': true,
      'isMilestone': false,
      'photoIds': <String>[],
    });
    expect(find.text('Saved!'), findsOneWidget);
    expect(find.text('+20 XP'), findsOneWidget);
    expect(find.text('1 day streak'), findsOneWidget);

    await tap(tester, find.text('View entry'));
    expect(find.text('Tea with Rohan.'), findsWidgets);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Your journey'), findsOneWidget);
    // The words were cleared after saving.
    await tap(tester, find.byTooltip('Add entry'));
    expect(find.text('You have an unsaved entry'), findsNothing);
  });

  testWidgets('blank text goes nowhere (TC-06)', (tester) async {
    await openWriting(tester);
    await tester.enterText(day, '   ');
    await tap(tester, find.text('See preview'));
    expect(find.text('Write a few words first'), findsOneWidget);
    expect(api.sent('entries/preview'), isEmpty);
  });

  testWidgets('discarding saves nothing (TC-08)', (tester) async {
    await openWriting(tester);
    await tester.enterText(day, 'secret');
    await tap(tester, find.text('See preview'));
    await tap(tester, find.byTooltip('Discard entry'));
    await tap(tester, find.text('Cancel'));
    expect(find.text('Preview your entry'), findsOneWidget);
    await tap(tester, find.byTooltip('Discard entry'));
    await tap(tester, find.text('Discard entry'));
    expect(find.text('Hey, Asha!'), findsOneWidget);
    expect(api.entries, isEmpty);
    await tap(tester, find.byTooltip('Add entry'));
    expect(find.text('You have an unsaved entry'), findsNothing);
  });

  testWidgets('words survive closing the app and no connection', (
    tester,
  ) async {
    await openWriting(tester);
    await tester.enterText(day, 'had tea with rohan');
    await tester.pump(const Duration(seconds: 1));
    api.offline = true;
    await tap(tester, find.text('See preview'));
    expect(find.text('The preview is not ready'), findsOneWidget);
    expect(find.textContaining('Could not connect'), findsOneWidget);

    api.offline = false;
    await openCapture(tester, signedIn: null);
    expect(find.text('had tea with rohan'), findsOneWidget);
    await tap(tester, find.text('You have an unsaved entry'));
    await tap(tester, find.text('See preview'));
    expect(find.text('Preview your entry'), findsOneWidget);
  });

  testWidgets('without AI help the user’s own words can be saved (TC-10)', (
    tester,
  ) async {
    api.preview = {
      ...api.preview,
      'fallback': true,
      'refinedText': 'had tea with rohan',
      'mood': null,
      'category': null,
    };
    await openWriting(tester);
    await tester.enterText(day, 'had tea with rohan');
    await tap(tester, find.text('See preview'));
    expect(find.textContaining('AI help is not available'), findsOneWidget);
    expect(find.text('Choose'), findsNWidgets(2));
    await tap(tester, find.text('Save entry'));
    expect(find.text('Saved!'), findsOneWidget);
  });

  testWidgets('a milestone is only offered when one was found', (tester) async {
    api.preview = {
      ...api.preview,
      'isMilestone': true,
      'milestoneTitle': 'First interview',
    };
    await openWriting(tester);
    await tester.enterText(day, 'my first interview');
    await tap(tester, find.text('See preview'));
    expect(find.text('First interview'), findsOneWidget);
    await tap(tester, find.text('Mark as a milestone?'));
    await tap(tester, find.text('Save entry'));
    final sent = api.sent('entries').singleWhere((r) => r.method == 'POST');
    expect((sent.body! as Map)['isMilestone'], isFalse);
  });

  testWidgets('a lost answer does not save twice (TC-35)', (tester) async {
    api.on('entries', (request) {
      if (request.method == 'GET') {
        return (200, {'items': <Object?>[], 'nextCursor': null});
      }
      return FakeApi.failure(409, 'CONFLICT');
    });
    await openWriting(tester);
    await tester.enterText(day, 'tea');
    await tap(tester, find.text('See preview'));
    await tap(tester, find.text('Save entry'));
    expect(find.text('Saved!'), findsOneWidget);
    expect(find.textContaining('XP'), findsNothing);
  });

  testWidgets('a failed save keeps the page and can be repeated', (
    tester,
  ) async {
    await openWriting(tester);
    await tester.enterText(day, 'tea');
    await tap(tester, find.text('See preview'));
    api.offline = true;
    await tap(tester, find.text('Save entry'));
    expect(find.textContaining('Could not connect'), findsOneWidget);
    api.offline = false;
    await tap(tester, find.text('Save entry'));
    expect(find.text('Saved!'), findsOneWidget);
  });

  group('voice', () {
    testWidgets('speaking, stopping and previewing', (tester) async {
      await startSpeaking(tester);
      expect(find.text("I'm listening..."), findsOneWidget);
      device.recorder.sound.add(0.8);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      final before = tester.widget<RecordingView>(find.byType(RecordingView));
      expect(before.levels.last, 0.8);
      expect(before.elapsed.inSeconds, greaterThanOrEqualTo(3));

      await tester.tap(find.byTooltip('Stop recording'));
      await tester.pumpAndSettle();
      expect(api.sent('media/sign-upload').single.body, {
        'purpose': 'entry_audio',
        'contentType': 'audio/mp4',
        'byteSize': 3,
      });
      expect(api.sent('upload').single.token, isNull);
      expect(api.sent('upload').single.body, [1, 2, 3]);
      expect(
        (api.sent('entries/preview').single.body! as Map)['inputType'],
        'voice',
      );
      await tap(tester, find.text('Save entry'));
      expect(find.text('Saved!'), findsOneWidget);
      expect(device.files, isEmpty);
    });

    testWidgets('a call or another app only pauses it', (tester) async {
      await startSpeaking(tester);
      await tester.pump(const Duration(seconds: 2));
      device.recorder.interruptions.add(true);
      await step(tester);
      expect(find.text('Paused'), findsOneWidget);
      RecordingView view() => tester.widget(find.byType(RecordingView));
      final kept = view().elapsed;
      await tester.pump(const Duration(seconds: 5));
      expect(view().elapsed, kept);
      await tester.tap(find.text('Continue recording'));
      await step(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(view().elapsed, greaterThan(kept + const Duration(seconds: 1)));

      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await step(tester);
      expect(find.text('Paused'), findsOneWidget);
      expect(device.recorder.calls, contains('pause'));

      // The phone had ended it: what was said is still used.
      device.recorder.resumeFails = true;
      await tester.tap(find.text('Continue recording'));
      await tester.pumpAndSettle();
      expect(find.text('Preview your entry'), findsOneWidget);
    });

    testWidgets('without the microphone the user can type (TC-34)', (
      tester,
    ) async {
      device.microphone = MicrophoneStart.denied;
      await startSpeaking(tester);
      expect(find.text('The microphone is off'), findsOneWidget);
      await tap(tester, find.text('Try again'));
      expect(find.text('The microphone is off'), findsOneWidget);
      await tap(tester, find.text('Type instead'));
      expect(find.text('Tell me about your day'), findsOneWidget);
    });

    testWidgets('a recording is kept until its words are ready', (
      tester,
    ) async {
      var working = false;
      api.on(
        'entries/preview',
        (_) => working
            ? (200, api.preview)
            : FakeApi.failure(503, 'AI_UNAVAILABLE'),
      );
      await startSpeaking(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byTooltip('Stop recording'));
      await tester.pumpAndSettle();
      expect(find.textContaining('The recording is kept'), findsOneWidget);

      working = true;
      await openCapture(tester, signedIn: null);
      expect(find.textContaining('Recording, 00:0'), findsOneWidget);
      await tap(tester, find.text('You have an unsaved entry'));
      expect(find.text('Preview your entry'), findsOneWidget);
    });

    testWidgets('trying again does not send the recording again', (
      tester,
    ) async {
      final codes = ['AI_UNAVAILABLE', 'NOT_FOUND'];
      api.on(
        'entries/preview',
        (_) => codes.isEmpty
            ? (200, api.preview)
            : FakeApi.failure(503, codes.removeAt(0)),
      );
      await startSpeaking(tester);
      await tester.tap(find.byTooltip('Stop recording'));
      await tester.pumpAndSettle();
      expect(api.sent('upload'), hasLength(1));
      // The server had removed the old file, so it is sent once more.
      await tap(tester, find.text('Try again'));
      expect(api.sent('upload'), hasLength(2));
      expect(find.text('Preview your entry'), findsOneWidget);
    });

    testWidgets('silence says so and nothing is saved', (tester) async {
      api.on(
        'entries/preview',
        (_) => FakeApi.failure(503, 'AI_UNAVAILABLE', ['audio']),
      );
      await startSpeaking(tester);
      await tester.tap(find.byTooltip('Stop recording'));
      await tester.pumpAndSettle();
      expect(find.text('No words were heard'), findsOneWidget);
    });
  });

  group('photos', () {
    Future<void> openPreview(WidgetTester tester) async {
      await openWriting(tester);
      await tester.enterText(day, 'tea');
      await tap(tester, find.text('See preview'));
    }

    Future<void> addPhoto(WidgetTester tester) async {
      await tap(tester, find.byTooltip('Add a photo'));
      await tap(tester, find.text('Choose a photo'));
    }

    testWidgets('are sent, limited and saved with the entry (TC-26)', (
      tester,
    ) async {
      await openPreview(tester);
      for (var i = 0; i < 5; i++) {
        await addPhoto(tester);
      }
      expect(find.byTooltip('Add a photo'), findsNothing);
      await tap(tester, find.byTooltip('Remove photo').first);
      expect(find.byTooltip('Add a photo'), findsOneWidget);
      await tap(tester, find.text('Save entry'));
      final sent = api.sent('entries').singleWhere((r) => r.method == 'POST');
      expect((sent.body! as Map)['photoIds'], [
        'media-2',
        'media-3',
        'media-4',
        'media-5',
      ]);
    });

    testWidgets('that are not pictures or fail are left out', (tester) async {
      await openPreview(tester);
      device.photo = Uint8List.fromList([1, 2, 3, 4]);
      await addPhoto(tester);
      expect(find.text('This photo could not be added'), findsOneWidget);
      expect(api.sent('media/sign-upload'), isEmpty);

      device.photo = onePixel;
      api.on('media/confirm', (_) => FakeApi.failure(400, 'VALIDATION_ERROR'));
      await addPhoto(tester);
      expect(find.byTooltip('Remove photo'), findsNothing);
      // The message above the button goes away by itself.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Save entry'));
      expect(find.text('Saved!'), findsOneWidget);
    });

    testWidgets('saving waits for a photo on its way', (tester) async {
      await openPreview(tester);
      final arrived = Completer<FakeReply>();
      api.on('upload', (_) => arrived.future);
      await tester.ensureVisible(find.byTooltip('Add a photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add a photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose a photo'));
      await step(tester);
      await tester.ensureVisible(find.text('Save entry'));
      await step(tester);
      await tester.tap(find.text('Save entry'));
      await step(tester);
      expect(find.text('Saved!'), findsNothing);
      arrived.complete((200, null));
      await tester.pumpAndSettle();
      expect(find.text('Saved!'), findsOneWidget);
      final sent = api.sent('entries').singleWhere((r) => r.method == 'POST');
      expect((sent.body! as Map)['photoIds'], ['media-1']);
    });

    testWidgets('a profile photo can be set and removed', (tester) async {
      setScreen(tester, const Size(390, 844));
      await pumpApp(tester, api: api, device: device);
      await tap(tester, find.text('Profile'));
      await tap(tester, find.text('Edit profile'));
      await tap(tester, find.text('Change photo'));
      await tap(tester, find.text('Choose a photo'));
      expect(api.sent('me').last.method, 'GET');
      expect(api.sent('me').where((r) => r.method == 'PATCH').single.body, {
        'photoMediaId': 'media-1',
      });
    });
  });

  for (final theme in AppThemeChoice.values) {
    testWidgets('${theme.name} recording fits when paused with large text', (
      tester,
    ) async {
      setScreen(tester, const Size(320, 568));
      await pumpThemed(
        tester,
        RecordingView(
          elapsed: const Duration(minutes: 12, seconds: 5),
          levels: const [0, 1],
          onStop: () {},
          onPause: () {},
          onResume: () {},
        ),
        theme: theme,
        textScale: 2,
        fullPage: true,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('12:05'), findsOneWidget);
    });
  }
}
