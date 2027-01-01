import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeRequest = ({
  String method,
  String path,
  Map<String, String> query,
  String? token,
  Object? body,
});
typedef FakeReply = (int status, Object? body);

/// Source of the server, to check that the app knows the same codes.
String serverFile(String path) =>
    File('../api/src/modules/$path').readAsStringSync();

/// The server's own list, so the app is tested with what it really gets.
Map<String, Object?> avatarCatalogue() {
  final source = serverFile('users/avatar-catalogue.ts');
  List<String> codes(String text) => [
    for (final word in RegExp("'([a-z_]+)'").allMatches(text)) word[1]!,
  ];
  final colours = codes(
    RegExp(r'COLOURS = \[(.*?)\]', dotAll: true).firstMatch(source)![1]!,
  );
  final table = RegExp(
    r'PARTS = \{(.*?)\n\}',
    dotAll: true,
  ).firstMatch(source)![1]!;
  final premium = RegExp(
    r'PREMIUM[^=]*= \{(.*?)\n\}',
    dotAll: true,
  ).firstMatch(source)![1]!;
  Map<String, List<String>> lists(String text) => {
    for (final row in RegExp(
      r'(\w+): (?:\[(.*?)\]|COLOURS)',
      dotAll: true,
    ).allMatches(text))
      row[1]!: row[2] == null ? colours : codes(row[2]!),
  };
  final paid = lists(premium);
  return {
    'parts': {
      for (final MapEntry(:key, :value) in lists(table).entries)
        key: [
          for (final code in value)
            {'code': code, 'premium': paid[key]?.contains(code) ?? false},
        ],
    },
  };
}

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
    'photoUrl': null,
    'avatar': null,
    'setupDone': true,
    'stats': {'entries': 0, 'entriesToday': 0, 'streak': 0, 'milestones': 0},
    'gamification': {'level': 1, 'xp': 0, 'xpToNext': 100},
  };

  Map<String, Object?> preferences = {
    'language': 'en',
    'theme': 'cartoon',
    'biographyStyle': 'storytelling',
    'reminderTime': null,
    'reminderSound': 'chime',
    'emailReminders': false,
    'pushReminders': true,
  };

  /// Newest first, as the server lists them.
  final entries = <Map<String, Object?>>[];
  int pageSize = 20;

  Map<String, Object?> addEntry(
    String id, {
    String date = '2026-05-25',
    String title = 'A quiet day',
    String? mood = 'happy',
    String? category = 'personal',
    bool bookmarked = false,
    String? audioUrl,
    List<String> photos = const [],
  }) {
    final entry = {
      'id': id,
      'entryDate': date,
      'title': title,
      'refinedText': title,
      'rawText': 'my words for $id',
      'mood': mood,
      'category': category,
      'isBookmarked': bookmarked,
      'isMilestone': false,
      'audioUrl': audioUrl,
      'photos': [
        for (final url in photos) {'id': url, 'url': url},
      ],
    };
    entries.add(entry);
    return entry;
  }

  /// What the server understood from the next words.
  Map<String, Object?> preview = {
    'previewId': 'preview-1',
    'fallback': false,
    'rawText': 'had tea with rohan',
    'refinedText': 'I had tea with Rohan.',
    'mood': 'calm',
    'category': 'friends',
    'isMilestone': false,
    'milestoneTitle': null,
  };

  Map<String, Object?> rewards = {
    'xp': 20,
    'streak': 1,
    'streakGrew': true,
    'level': 1,
    'levelUp': false,
    'badges': <Object?>[],
  };

  /// The biography, oldest chapter first.
  final chapters = <Map<String, Object?>>[];
  bool writing = false;

  void addChapter(
    String id, {
    String title = 'A new start',
    String content = 'I began something new.',
    String period = '2026-05',
    bool edited = false,
  }) => chapters.add({
    'id': id,
    'number': chapters.length + 1,
    'title': title,
    'content': content,
    'sortOrder': chapters.length,
    'period': period,
    'userEdited': edited,
    'updatedAt': 'v1',
    'photos': <Object?>[],
  });

  FakeReply? _book(FakeRequest request) {
    switch ((request.method, request.path)) {
      case ('GET', 'biography'):
        return (
          200,
          {
            'chapters': chapters.length,
            'pages': chapters.length * 2,
            'completionPct': 12,
            'updating': writing,
          },
        );
      case ('GET', 'biography/chapters'):
        return (200, {'items': chapters});
      case ('POST', 'biography/regenerate'):
        return (202, {'queued': 1});
    }
    const start = 'biography/chapters/';
    if (!request.path.startsWith(start)) return null;
    final id = request.path.substring(start.length);
    final chapter = chapters.where((item) => item['id'] == id).firstOrNull;
    if (chapter == null) return failure(404, 'NOT_FOUND');
    if (request.body case final Map<String, Object?> changes) {
      chapter
        ..addAll(changes)
        ..addAll({'userEdited': true, 'updatedAt': 'v2'});
    }
    return (200, chapter);
  }

  /// What the server tells the character on Home to do.
  Map<String, Object?> motivation = {
    'source': 'figures',
    'reason': 'keep_streak',
    'count': 1,
    'feeling': 'happy',
    'gesture': 'motivate',
    'message': null,
    'updating': false,
  };

  Map<String, Object?> insights = {
    'days': 7,
    'entries': 0,
    'recordedDays': 0,
    'productiveDays': 0,
    'newLearnings': 0,
    'achievements': 0,
    'mood': null,
    'summary': null,
  };

  Map<String, Object?> entitlement = {
    'premium': false,
    'expiresAt': null,
    'store': null,
    'productId': 'premium_export',
    'available': true,
    'test': true,
  };

  FakeReply? _diary(FakeRequest request) {
    final body = request.body;
    switch ((request.method, request.path)) {
      case ('GET', 'me/avatar-catalogue'):
        return (200, avatarCatalogue());
      case ('GET', 'insights/motivation'):
        return (200, motivation);
      case ('GET', 'insights'):
        return (200, insights);
      case ('GET', 'mood'):
        return (200, {'points': <Object?>[], 'summary': <String, Object?>{}});
      case ('GET', 'magical/recap'):
        return (200, {'scenes': <Object?>[]});
      case ('GET', 'magical/time-machine') || ('GET', 'future-letters'):
        return (200, {'items': <Object?>[]});
      case ('GET', 'billing/entitlement'):
        return (200, entitlement);
      case ('GET', 'entries'):
        final found = [
          for (final entry in entries)
            if ((request.query['bookmarked'] == null ||
                    entry['isBookmarked'] == true) &&
                (request.query['date'] == null ||
                    entry['entryDate'] == request.query['date']))
              entry,
        ];
        final from = int.parse(request.query['cursor'] ?? '0');
        final to = from + pageSize;
        return (
          200,
          {
            'items': found.skip(from).take(pageSize).toList(),
            'nextCursor': to < found.length ? '$to' : null,
          },
        );
      case ('GET', 'entries/calendar'):
        return (
          200,
          {
            'days': [
              for (final entry in entries.reversed)
                if ((entry['entryDate']! as String).startsWith(
                  request.query['month']!,
                ))
                  {'date': entry['entryDate'], 'mood': entry['mood']},
            ],
          },
        );
      case ('GET', 'milestones') || ('GET', 'achievements'):
        return (200, {'items': <Object?>[]});
      case ('GET', 'gamification'):
        return (
          200,
          {'streak': 0, 'bestStreak': 0, 'week': List.filled(7, false)},
        );
      case ('POST', 'entries/preview'):
        return (200, preview);
      case ('POST', 'media/sign-upload'):
        return (
          200,
          {
            'mediaId': 'media-${sent('media/sign-upload').length}',
            'objectKey': 'users/user-1/file-${requests.length}',
            'uploadUrl': 'http://api.test/v1/upload',
          },
        );
      case ('PUT', 'upload') || ('POST', 'media/confirm'):
        return (200, {'status': 'ready'});
      case ('POST', 'entries'):
        final sent = body! as Map<String, Object?>;
        final entry = addEntry(
          'saved',
          title: sent['refinedText']! as String,
          mood: sent['mood'] as String?,
          category: sent['category'] as String?,
          bookmarked: sent['isBookmarked']! as bool,
        );
        entries
          ..remove(entry)
          ..insert(0, entry);
        return (201, {...entry, 'rewards': rewards});
    }
    if (!request.path.startsWith('entries/')) return null;
    final id = request.path.substring(8);
    final entry = entries.where((entry) => entry['id'] == id).firstOrNull;
    if (entry == null) return failure(404, 'NOT_FOUND');
    if (request.method == 'DELETE') entries.remove(entry);
    if (body case final Map<String, Object?> changes) {
      entry.addAll(changes);
      entry['title'] = entry['refinedText'];
    }
    return (200, entry);
  }

  /// Saves changes the way the server does.
  FakeReply _default(FakeRequest request) {
    if (_diary(request) ?? _book(request) case final reply?) return reply;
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
      method: options.method,
      query: options.uri.queryParameters,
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
    if (body is Uint8List) return ResponseBody.fromBytes(body, status);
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
