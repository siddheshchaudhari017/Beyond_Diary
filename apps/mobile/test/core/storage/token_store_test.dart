import 'package:beyond_diary/core/storage/token_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const storage = FlutterSecureStorage();
  Future<TokenStore> load() async =>
      TokenStore.load(storage, await SharedPreferences.getInstance());

  setUp(() {
    SharedPreferences.setMockInitialValues({'installed': true});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('a saved session survives a restart until it is cleared', () async {
    final store = await load();
    expect(store.tokens, isNull);
    await store.save((access: 'a', refresh: 'r'));
    expect((await load()).tokens, (access: 'a', refresh: 'r'));
    await store.clear();
    expect((await load()).tokens, isNull);
  });

  test('tokens are never written to ordinary preferences', () async {
    await (await load()).save((access: 'secret-a', refresh: 'secret-r'));
    final preferences = await SharedPreferences.getInstance();
    for (final key in preferences.getKeys()) {
      expect('${preferences.get(key)}', isNot(contains('secret')));
    }
  });

  test('a new installation ignores a session left on the phone', () async {
    await (await load()).save((access: 'a', refresh: 'r'));
    SharedPreferences.setMockInitialValues({});
    expect((await load()).tokens, isNull);
    expect(await storage.readAll(), isEmpty);
  });

  test('an unreadable session means signing in again', () async {
    FlutterSecureStorage.setMockInitialValues({'session': 'damaged'});
    expect((await load()).tokens, isNull);
    expect(await storage.readAll(), isEmpty);
  });
}
