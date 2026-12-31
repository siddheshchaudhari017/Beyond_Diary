import 'dart:async';

import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/core/storage/token_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_api.dart';

void main() {
  late FakeApi api;
  late TokenStore store;
  late ApiClient client;
  late int ended;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'installed': true});
    FlutterSecureStorage.setMockInitialValues({
      'session': '{"access":"access-0","refresh":"refresh-0"}',
    });
    store = await TokenStore.load(
      const FlutterSecureStorage(),
      await SharedPreferences.getInstance(),
    );
    api = FakeApi();
    client = ApiClient(
      Dio(BaseOptions(baseUrl: 'http://api.test/v1/'))..httpClientAdapter = api,
      store,
    );
    addTearDown(client.close);
    ended = 0;
    client.sessionEnded.listen((_) => ended++);
  });

  void expireFirstToken() => api.on(
    'me',
    (request) => request.token == 'access-0'
        ? FakeApi.failure(401, 'UNAUTHENTICATED')
        : (200, {'seen': request.token}),
  );

  Matcher fails(String code) =>
      throwsA(isA<ApiException>().having((error) => error.code, 'code', code));

  test('parallel requests with an expired token refresh once', () async {
    expireFirstToken();
    api.on('auth/refresh', (_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return api.session();
    });

    final results = await Future.wait([
      for (var i = 0; i < 5; i++) client.get('me'),
    ]);

    expect(results, everyElement({'seen': 'access-1'}));
    final refreshes = api.sent('auth/refresh');
    expect(refreshes, hasLength(1));
    expect(refreshes.single.body, {'refreshToken': 'refresh-0'});
    expect(store.tokens, (access: 'access-1', refresh: 'refresh-1'));
    expect(ended, 0);
  });

  test('a slow request does not refresh a session renewed meanwhile', () async {
    final slow = Completer<FakeReply>();
    var calls = 0;
    api
      ..on('auth/refresh', (_) => api.session())
      ..on('me', (request) {
        if (request.token != 'access-0') return (200, const {});
        return calls++ == 0
            ? slow.future
            : FakeApi.failure(401, 'UNAUTHENTICATED');
      });

    final first = client.get('me');
    await client.get('me');
    slow.complete(FakeApi.failure(401, 'UNAUTHENTICATED'));
    await first;
    expect(api.sent('auth/refresh'), hasLength(1));
  });

  test('a refused refresh ends the session once', () async {
    expireFirstToken();
    api.on('auth/refresh', (_) => FakeApi.failure(401, 'UNAUTHENTICATED'));
    await Future.wait([
      for (var i = 0; i < 3; i++)
        expectLater(client.get('me'), fails(ApiException.unauthenticated)),
    ]);
    await pumpEventQueue();
    expect(store.tokens, isNull);
    expect(ended, 1);
  });

  test('losing the connection keeps the session', () async {
    expireFirstToken();
    api.on('auth/refresh', (_) {
      throw DioException.connectionError(
        requestOptions: RequestOptions(),
        reason: 'offline',
      );
    });
    await expectLater(client.get('me'), fails(ApiException.offline));
    expect(store.tokens?.refresh, 'refresh-0');
    expect(ended, 0);

    api.on('auth/refresh', (_) => api.session());
    expect(await client.get('me'), {'seen': 'access-1'});
  });

  test('logging out during a refresh stays logged out', () async {
    expireFirstToken();
    final refresh = Completer<FakeReply>();
    api.on('auth/refresh', (_) => refresh.future);
    final result = expectLater(
      client.get('me'),
      fails(ApiException.unauthenticated),
    );
    await pumpEventQueue();
    await store.clear();
    refresh.complete(api.session());
    await result;
    expect(store.tokens, isNull);
  });

  test('public requests never carry the token', () async {
    api.on('auth/login', (_) => api.session());
    await client.postPublic('auth/login', const <String, String>{});
    expect(api.sent('auth/login').single.token, isNull);
  });

  test('errors keep the code and field names, not the server text', () async {
    api.on(
      'auth/register',
      (_) => FakeApi.failure(400, 'VALIDATION_ERROR', ['email']),
    );
    await expectLater(
      client.postPublic('auth/register', const <String, String>{}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', ApiException.invalid)
            .having((e) => e.fields, 'fields', {'email'})
            .having((e) => '$e', 'text', isNot(contains('Server text'))),
      ),
    );
    api.on('me', (_) => (502, null));
    await expectLater(client.get('me'), fails(ApiException.unknown));
  });
}
