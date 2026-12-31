import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Tokens = ({String access, String refresh});

/// Loaded in `main`, so the first screen already knows if someone is signed in.
final tokenStoreProvider = Provider<TokenStore>(
  (ref) => throw StateError('tokenStoreProvider was not overridden'),
);

/// Keeps the session in the phone's secure storage.
class TokenStore {
  TokenStore._(this._storage, this._tokens);

  static const _key = 'session';
  static const _installedKey = 'installed';

  final FlutterSecureStorage _storage;
  Tokens? _tokens;

  Tokens? get tokens => _tokens;

  static Future<TokenStore> load(
    FlutterSecureStorage storage,
    SharedPreferences preferences,
  ) async {
    // iOS keeps secure storage when an app is removed. A new installation must
    // not open the previous owner's diary.
    if (preferences.getBool(_installedKey) != true) {
      await storage.delete(key: _key);
      await preferences.setBool(_installedKey, true);
    }
    return TokenStore._(storage, await _read(storage));
  }

  static Future<Tokens?> _read(FlutterSecureStorage storage) async {
    try {
      final saved = await storage.read(key: _key);
      if (saved == null) return null;
      final json = jsonDecode(saved) as Map<String, dynamic>;
      return (
        access: json['access'] as String,
        refresh: json['refresh'] as String,
      );
    } on Object {
      // Unreadable, for example after the phone's keys changed. Signing in
      // again repairs it.
      await storage.delete(key: _key);
      return null;
    }
  }

  Future<void> save(Tokens tokens) async {
    _tokens = tokens;
    await _storage.write(
      key: _key,
      value: jsonEncode({'access': tokens.access, 'refresh': tokens.refresh}),
    );
  }

  Future<void> clear() async {
    _tokens = null;
    await _storage.delete(key: _key);
  }
}
