import 'dart:async';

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

  /// For routes that work without signing in.
  Future<Map<String, dynamic>> postPublic(String path, Object body) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> _private(
    String method,
    String path, [
    Object? body,
  ]) async {
    final used = _store.tokens;
    if (used == null) {
      throw const ApiException(ApiException.unauthenticated);
    }
    try {
      return await _send(method, path, body: body, token: used.access);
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
    return _send(method, path, body: body, token: renewed.access);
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
  }) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        options: Options(
          method: method,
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
