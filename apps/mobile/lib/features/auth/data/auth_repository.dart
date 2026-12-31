import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/core/storage/token_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

/// Reads the phone's timezone, for example `Asia/Kolkata`. Streak days depend
/// on it. Replaced in tests.
final timezoneProvider = Provider<Future<String> Function()>(
  (ref) =>
      () async => (await FlutterTimezone.getLocalTimezone()).identifier,
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStoreProvider),
    ref.watch(timezoneProvider),
  ),
);

enum SocialAccount { google, apple }

class AuthRepository {
  AuthRepository(this._api, this._store, this._timezone);

  final ApiClient _api;
  final TokenStore _store;
  final Future<String> Function() _timezone;

  /// These return whether the email address is already confirmed.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async => _signIn('register', {
    'displayName': name,
    'email': email,
    'password': password,
    'timezone': await _timezone(),
  });

  Future<bool> logIn({required String email, required String password}) =>
      _signIn('login', {'email': email, 'password': password});

  /// Uses the server's test accounts. Real Google and Apple sign-in replace
  /// this before release.
  Future<bool> signInWithTestAccount(SocialAccount account) async => _signIn(
    account.name,
    {'idToken': 'mock-${account.name}', 'timezone': await _timezone()},
  );

  Future<bool> _signIn(String path, Map<String, Object> body) async {
    final json = await _api.postPublic('auth/$path', body);
    await _store.save(ApiClient.tokensFrom(json));
    return (json['user'] as Map<String, dynamic>)['emailVerified'] as bool;
  }

  Future<void> logOut() async {
    try {
      await _api.post('auth/logout');
    } finally {
      await _store.clear();
    }
  }

  /// The server ends every session at once and erases the diary afterwards.
  Future<void> deleteAccount() => _api.delete('me', {'confirm': true});

  Future<void> forgetSession() => _store.clear();

  Future<void> verifyEmail(String code) =>
      _api.post('auth/verify-email', {'code': code});

  Future<void> resendVerification() => _api.post('auth/verify-email/resend');

  Future<void> requestPasswordReset(String email) =>
      _api.postPublic('auth/forgot-password', {'email': email});

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _api.postPublic('auth/reset-password', {
    'email': email,
    'code': code,
    'newPassword': newPassword,
  });
}
