import 'dart:convert';
import 'dart:typed_data';

import 'package:beyond_diary/core/design/components/app_button.dart';
import 'package:beyond_diary/features/premium/story_book.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

  Future<void> openSettings(WidgetTester tester, String row) async {
    setScreen(tester, const Size(390, 1200));
    await pumpApp(tester, api: api, device: device);
    await tap(tester, find.text('Profile').last);
    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text(row));
  }

  void exports(String start, String status, List<Map<String, Object?>> steps) {
    var step = 0;
    final file = Uint8List.fromList(utf8.encode('the file'));
    api
      ..on(start, (_) => (202, {'exportId': 'x', 'jobId': 'j'}))
      ..on('$status/x', (_) => (200, {'exportId': 'x', ...steps[step++]}))
      ..on('download', (_) => (200, file));
  }

  const ready = {
    'status': 'ready',
    'downloadUrl': 'http://api.test/v1/download',
  };

  testWidgets('a free account can only make a clearly marked test purchase', (
    tester,
  ) async {
    api.on('billing/verify', (request) {
      api.entitlement = {...api.entitlement, 'premium': true};
      return (200, api.entitlement);
    });
    await openSettings(tester, 'Premium');
    expect(find.text('Make my PDF'), findsNothing);
    expect(find.textContaining('does not charge'), findsOneWidget);
    await tap(tester, find.text('Try a test purchase'));
    expect(api.sent('billing/verify').single.body, {
      'store': 'google',
      'productId': 'premium_export',
      'receipt': 'mock-unknown',
    });
    expect(find.text('You have Premium'), findsOneWidget);
  });

  testWidgets('nothing can be bought before the stores are connected', (
    tester,
  ) async {
    api.entitlement = {...api.entitlement, 'available': false, 'test': false};
    await openSettings(tester, 'Premium');
    expect(find.text('Premium cannot be bought yet'), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets('Premium waits for the PDF and saves it', (tester) async {
    api.entitlement = {...api.entitlement, 'premium': true};
    exports('biography/export', 'biography/exports', [
      {'status': 'queued', 'downloadUrl': null},
      ready,
    ]);
    await openSettings(tester, 'Premium');
    await tester.tap(find.text('Make my PDF'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('being put together'), findsOneWidget);
    expect(find.byType(BookCover), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Your book is ready'), findsOneWidget);
    // The character of the user was sent along for the printed cover.
    expect(api.requests.firstWhere((r) => r.path == 'biography/export').body, {
      'character': base64Encode(onePixel),
    });
    expect(device.saved, isEmpty);
    await tap(tester, find.text('Save or share'));
    final file = device.saved.single;
    expect(file.type, 'application/pdf');
    expect(file.name, endsWith('.pdf'));
    expect(utf8.decode(file.bytes), 'the file');
    // The signed link must never see the user's token.
    expect(api.sent('download').single.token, isNull);
  });

  testWidgets('a failed file is explained and can be made again', (
    tester,
  ) async {
    exports('me/export-data', 'me/export-data', [
      {'status': 'failed', 'downloadUrl': null},
      ready,
    ]);
    await openSettings(tester, 'Download my data');
    await tester.tap(find.text('Prepare my file'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('The file could not be made. Try again'), findsOneWidget);
    await tester.tap(find.text('Prepare my file'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save or share'));
    expect(device.saved.single.name, endsWith('.zip'));
  });

  group('deleting the account', () {
    Future<void> confirm(WidgetTester tester) async {
      await tap(tester, find.textContaining('I understand'));
      await tap(tester, find.widgetWithText(AppButton, 'Delete my account'));
      await tap(tester, find.text('Delete my account').last);
    }

    testWidgets('needs two confirmations and forgets everything here', (
      tester,
    ) async {
      await openSettings(tester, 'Delete account');
      final button = find.widgetWithText(AppButton, 'Delete my account');
      expect(tester.widget<AppButton>(button).onPressed, isNull);
      await tap(tester, find.textContaining('I understand'));
      await tap(tester, button);
      await tap(tester, find.text('Cancel'));
      expect(api.requests.where((r) => r.method == 'DELETE'), isEmpty);

      SharedPreferences.setMockInitialValues({
        'installed': true,
        'onboarded': true,
        'book-place-unknown': '{"chapter":"a","offset":3}',
        'book-marks-unknown': '[{"chapter":"a","offset":3}]',
      });
      SharedPreferences.resetStatic();
      api.on(
        'me',
        (request) => (
          request.method == 'DELETE' ? 202 : 200,
          request.method == 'DELETE' ? {'queued': true} : api.user,
        ),
      );
      await openSettings(tester, 'Delete account');
      await const FlutterSecureStorage().write(
        key: 'draft.unknown',
        value: '{"text":"secret","answers":{}}',
      );
      await confirm(tester);
      expect(api.requests.where((r) => r.method == 'DELETE').single.body, {
        'confirm': true,
      });
      expect(find.text('Welcome back'), findsOneWidget);
      const storage = FlutterSecureStorage();
      expect(await storage.read(key: 'session'), isNull);
      expect(await storage.read(key: 'draft.unknown'), isNull);
      final saved = await SharedPreferences.getInstance();
      expect(saved.getString('book-place-unknown'), isNull);
      expect(saved.getString('book-marks-unknown'), isNull);
    });

    testWidgets('a refusal keeps the user signed in', (tester) async {
      await openSettings(tester, 'Delete account');
      api.on('me', (_) => FakeApi.failure(500, 'INTERNAL_ERROR'));
      await confirm(tester);
      expect(find.text('Something went wrong. Try again'), findsOneWidget);
      expect(
        await const FlutterSecureStorage().read(key: 'session'),
        isNotNull,
      );
    });
  });
}
