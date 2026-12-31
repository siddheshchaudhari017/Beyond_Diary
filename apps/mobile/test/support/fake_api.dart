import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeRequest = ({String path, String? token, Object? body});
typedef FakeReply = (int status, Object? body);

/// Stands in for the server at the network level, so the app's real client,
/// token handling and screens are all exercised.
class FakeApi implements HttpClientAdapter {
  final requests = <FakeRequest>[];
  final _replies = <String, FutureOr<FakeReply> Function(FakeRequest)>{};
  bool offline = false;

  Map<String, Object?> user = {
    'id': 'user-1',
    'displayName': 'Asha Rao',
    'email': 'asha@example.com',
    'emailVerified': true,
    'accountType': 'free',
    'tagline': null,
    'stats': {'entries': 0, 'entriesToday': 0, 'streak': 0, 'milestones': 0},
    'gamification': {'level': 1, 'xp': 0, 'xpToNext': null},
  };

  Map<String, Object?> preferences = {
    'language': 'en',
    'theme': 'light',
    'biographyStyle': 'storytelling',
    'reminderTime': null,
    'reminderSound': 'chime',
    'emailReminders': false,
    'pushReminders': true,
  };

  /// Saves changes the way the server does.
  FakeReply _default(FakeRequest request) {
    final record = switch (request.path) {
      'me' => user,
      'me/preferences' => preferences,
      _ => throw StateError('No reply prepared for ${request.path}'),
    };
    if (request.body case final Map<String, Object?> changes) {
      record.addAll(changes);
      if (record['tagline'] == '') record['tagline'] = null;
    }
    return (200, record);
  }

  void on(String path, FutureOr<FakeReply> Function(FakeRequest) reply) =>
      _replies[path] = reply;

  List<FakeRequest> sent(String path) => [
    for (final request in requests)
      if (request.path == path) request,
  ];

  FakeReply session({String suffix = '1', int status = 200}) => (
    status,
    {
      'accessToken': 'access-$suffix',
      'refreshToken': 'refresh-$suffix',
      'user': user,
    },
  );

  static FakeReply failure(int status, String code, [List<String>? fields]) => (
    status,
    {
      'error': {
        'code': code,
        'message': 'Server text that must not be shown',
        'details': [
          for (final field in fields ?? const <String>[])
            {'field': field, 'message': 'Server text that must not be shown'},
        ],
      },
    },
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final request = (
      path: options.uri.path.replaceFirst('/v1/', ''),
      token: (options.headers['Authorization'] as String?)?.replaceFirst(
        'Bearer ',
        '',
      ),
      body: options.data as Object?,
    );
    requests.add(request);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final reply = _replies[request.path];
    final (status, body) = reply != null
        ? await reply(request)
        : _default(request);
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        if (body != null) Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
