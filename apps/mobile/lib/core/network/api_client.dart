import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:beyond_diary/core/config/public_config.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/core/storage/token_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Replaced in tests.
final httpAdapterProvider = Provider<HttpClientAdapter?>((ref) => null);

final apiClientProvider = Provider<ApiClient>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: '${ref.watch(publicConfigProvider).apiBaseUrl.resolve('/v1/')}',
      connectTimeout: const Duration(seconds: 15),
      // A free server sleeps when unused and needs about a minute to wake up.
      receiveTimeout: const Duration(seconds: 90),
    ),
  );
  final adapter = ref.watch(httpAdapterProvider);
  if (adapter != null) dio.httpClientAdapter = adapter;
  final client = ApiClient(dio, ref.watch(tokenStoreProvider));
  ref.onDispose(client.close);
  return client;
});

/// The only place that talks to the server and handles tokens.
class ApiClient {
  ApiClient(this._dio, this._store);

  final Dio _dio;
  final TokenStore _store;
  final _sessionEnded = StreamController<void>.broadcast();
  Future<void>? _refreshing;

  /// The device's clock disagrees with the server, so it cannot tell when a
  /// token ends. The server's answer still can.
  bool _clockIsWrong = false;

  /// Fires when the server no longer accepts this sign-in.
  Stream<void> get sessionEnded => _sessionEnded.stream;

  Future<Map<String, dynamic>> get(String path) => _private('GET', path);

  Future<Map<String, dynamic>> post(String path, [Object? body]) =>
      _private('POST', path, body);

  Future<Map<String, dynamic>> patch(String path, Object body) =>
      _private('PATCH', path, body);

  Future<Map<String, dynamic>> put(String path, Object body) =>
      _private('PUT', path, body);

  Future<void> delete(String path, [Object? body]) =>
      _private('DELETE', path, body);

  /// For answers that take a while, such as speech and AI text.
  Future<Map<String, dynamic>> postSlow(String path, Object body) =>
      _private('POST', path, body, const Duration(seconds: 150));

  /// Sends a file straight to storage, with a link the server signed.
  Future<void> upload(String url, Uint8List bytes, String contentType) async {
    try {
      await _dio.put<Object?>(
        url,
        data: bytes,
        options: Options(
          contentType: contentType,
          responseType: ResponseType.plain,
          sendTimeout: const Duration(minutes: 3),
          receiveTimeout: const Duration(minutes: 1),
        ),
      );
    } on DioException catch (error) {
      throw _describe(error);
    }
  }

  /// Fetches a file with a link the server signed.
  Future<Uint8List> download(String url) async {
    try {
      final response = await _dio.get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(minutes: 5),
        ),
      );
      return Uint8List.fromList(response.data!);
    } on DioException catch (error) {
      throw _describe(error);
    }
  }

  /// Keeps one person's unsaved words apart from another's on this device.
  /// The server never trusts it.
  String get userId => switch (_claims(_store.tokens?.access)) {
    {'sub': final String id} => id,
    _ => 'unknown',
  };

  static Map<String, dynamic> _claims(String? token) {
    try {
      final payload = base64Url.normalize(token!.split('.')[1]);
      return jsonDecode(utf8.decode(base64Url.decode(payload)))
          as Map<String, dynamic>;
    } on Object {
      return const {};
    }
  }

  static bool _hasEnded(Tokens tokens) => switch (_claims(tokens.access)) {
    {'exp': final int end} =>
      DateTime.now()
          .add(const Duration(seconds: 5))
          .isAfter(DateTime.fromMillisecondsSinceEpoch(end * 1000)),
    _ => false,
  };

  /// For routes that work without signing in.
  Future<Map<String, dynamic>> postPublic(String path, Object body) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> _private(
    String method,
    String path, [
    Object? body,
    Duration? patience,
  ]) async {
    // Asking first saves a request that the server would only turn away.
    if (_store.tokens case final old? when !_clockIsWrong && _hasEnded(old)) {
      await _renew(old);
      if (_store.tokens case final fresh?) _clockIsWrong = _hasEnded(fresh);
    }
    final used = _store.tokens;
    if (used == null) {
      throw const ApiException(ApiException.unauthenticated);
    }
    try {
      return await _send(
        method,
        path,
        body: body,
        token: used.access,
        patience: patience,
      );
    } on ApiException catch (error) {
      if (error.code != ApiException.unauthenticated) rethrow;
    }

    // Another request may already have renewed the session meanwhile.
    if (_store.tokens == used) await _renew(used);
    final renewed = _store.tokens;
    if (renewed == null) {
      throw const ApiException(ApiException.unauthenticated);
    }
    return _send(
      method,
      path,
      body: body,
      token: renewed.access,
      patience: patience,
    );
  }

  Future<void> _renew(Tokens used) =>
      _refreshing ??= _refresh(used).whenComplete(() => _refreshing = null);

  /// Runs once however many requests need it: the server treats a second use
  /// of the same refresh token as theft and ends the session.
  Future<void> _refresh(Tokens used) async {
    try {
      final json = await _send(
        'POST',
        'auth/refresh',
        body: {'refreshToken': used.refresh},
      );
      // The user may have logged out while waiting.
      if (_store.tokens == used) await _store.save(tokensFrom(json));
    } on ApiException catch (error) {
      // Without a connection the session may still be good, so keep it.
      if (error.code != ApiException.unauthenticated) rethrow;
      if (_store.tokens == used) {
        await _store.clear();
        _sessionEnded.add(null);
      }
    }
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Object? body,
    String? token,
    Duration? patience,
  }) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        options: Options(
          method: method,
          receiveTimeout: patience,
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      final data = response.data;
      return data is Map<String, dynamic> ? data : const {};
    } on DioException catch (error) {
      throw _describe(error);
    }
  }

  static ApiException _describe(DioException error) {
    final response = error.response;
    if (response == null) return const ApiException(ApiException.offline);
    if (response.data case {
      'error': {'code': final String code, 'details': final List<dynamic> list},
    }) {
      return ApiException(
        code,
        fields: {
          for (final item in list)
            if (item case {'field': final String field}) field,
        },
      );
    }
    return const ApiException(ApiException.unknown);
  }

  static Tokens tokensFrom(Map<String, dynamic> json) => (
    access: json['accessToken'] as String,
    refresh: json['refreshToken'] as String,
  );

  void close() {
    _dio.close(force: true);
    unawaited(_sessionEnded.close());
  }
}
