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
      receiveTimeout: const Duration(seconds: 30),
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
  String get userId {
    try {
      final payload = _store.tokens!.access.split('.')[1];
      final json = utf8.decode(base64Url.decode(base64Url.normalize(payload)));
      return (jsonDecode(json) as Map<String, dynamic>)['sub'] as String;
    } on Object {
      return 'unknown';
    }
  }

  /// For routes that work without signing in.
  Future<Map<String, dynamic>> postPublic(String path, Object body) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> _private(
    String method,
    String path, [
    Object? body,
    Duration? patience,
  ]) async {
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
    if (_store.tokens == used) {
      await (_refreshing ??= _refresh(used).whenComplete(() {
        _refreshing = null;
      }));
    }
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
