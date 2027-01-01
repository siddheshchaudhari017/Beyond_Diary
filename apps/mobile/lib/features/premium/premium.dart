import 'dart:convert';

import 'package:beyond_diary/core/device/device_files.dart';
import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/features/avatar/avatar_drawing.dart';
import 'package:beyond_diary/features/avatar/avatar_view.dart';
import 'package:beyond_diary/features/journal/journal.dart';
import 'package:beyond_diary/features/profile/profile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Entitlement = ({
  bool premium,
  DateTime? expiresAt,
  String productId,

  /// False until the stores are connected.
  bool available,

  /// Purchases are pretend and cost nothing.
  bool test,
});

Entitlement _read(Map<String, dynamic> json) => (
  premium: json['premium'] as bool,
  expiresAt: DateTime.tryParse('${json['expiresAt']}')?.toLocal(),
  productId: json['productId'] as String,
  available: json['available'] as bool,
  test: json['test'] as bool,
);

/// What the server says about this account. The app never decides it.
final entitlementProvider =
    AsyncNotifierProvider.autoDispose<EntitlementController, Entitlement>(
      EntitlementController.new,
    );

class EntitlementController extends AsyncNotifier<Entitlement> {
  @override
  Future<Entitlement> build() async {
    ref.watch(diaryChangesProvider);
    return _read(await ref.watch(apiClientProvider).get('billing/entitlement'));
  }

  /// The pretend purchase of a development server. Asking for it again is also
  /// how a purchase is restored.
  Future<void> buyTest() async {
    final api = ref.read(apiClientProvider);
    final json = await api.post('billing/verify', {
      'store': defaultTargetPlatform == TargetPlatform.iOS ? 'apple' : 'google',
      'productId': state.requireValue.productId,
      'receipt': 'mock-${api.userId}',
    });
    if (!ref.mounted) return;
    state = AsyncData(_read(json));
    ref.invalidate(profileProvider);
  }
}

enum ExportKind {
  book('biography/export', 'biography/exports', 'pdf', 'application/pdf'),
  data('me/export-data', 'me/export-data', 'zip', 'application/zip');

  const ExportKind(this._start, this._status, this._extension, this._type);

  final String _start;
  final String _status;
  final String _extension;
  final String _type;
}

/// Between two looks at whether the file is ready.
const _pause = Duration(seconds: 2);
const _patience = Duration(minutes: 5);

/// The finished file, or null while there is none.
///
/// The server writes the file in the background and this waits for it. The
/// user then saves it with a second tap, because browsers only allow a
/// download that directly follows one.
final exportProvider = AsyncNotifierProvider.autoDispose
    .family<ExportController, Uint8List?, ExportKind>(ExportController.new);

class ExportController extends AsyncNotifier<Uint8List?> {
  ExportController(this.kind);

  final ExportKind kind;

  @override
  Future<Uint8List?> build() async {
    ref.watch(apiClientProvider);
    ref.watch(diaryChangesProvider);
    return null;
  }

  Future<void> make() async {
    if (state.isLoading) return;
    final alive = ref.keepAlive();
    state = const AsyncLoading();
    final result = await AsyncValue.guard(_wait);
    if (ref.mounted) state = result;
    alive.close();
  }

  Future<Uint8List?> _wait() async {
    final api = ref.read(apiClientProvider);
    var export = await api.post(kind._start, {
      if (kind == ExportKind.book) 'character': ?await _character(),
    });
    final id = export['exportId'] as String;
    final deadline = DateTime.now().add(_patience);
    while (ref.mounted) {
      if (export['status'] == 'failed' || export['status'] == 'replaced') break;
      if (export['downloadUrl'] case final String url) return api.download(url);
      if (DateTime.now().isAfter(deadline)) break;
      await Future<void>.delayed(_pause);
      export = await api.get('${kind._status}/$id');
    }
    throw const ApiException(ApiException.unknown);
  }

  /// The user's own character for the cover. A book without it is still a book.
  Future<String?> _character() async {
    try {
      final drawing = ref.read(characterDrawingProvider);
      return base64Encode(await drawing(ref.read(userAvatarProvider)));
    } on Object {
      return null;
    }
  }

  Future<void> save() => ref
      .read(deviceFilesProvider)
      .saveFile(
        state.requireValue!,
        'beyond-diary-${dateCode(DateTime.now())}.${kind._extension}',
        kind._type,
      );
}
