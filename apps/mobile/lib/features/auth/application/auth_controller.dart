import 'package:beyond_diary/core/network/api_client.dart';
import 'package:beyond_diary/core/network/api_exception.dart';
import 'package:beyond_diary/core/storage/token_store.dart';
import 'package:beyond_diary/features/auth/data/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthState {
  /// Nobody has signed in since the app opened.
  guest,

  /// Logged out on purpose, or deleted the account.
  loggedOut,

  /// The session ended by itself.
  signedOut,

  /// Signed in, with an email address that still needs its code.
  registered,
  signedIn;

  bool get isSignedIn => this == registered || this == signedIn;
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends Notifier<AuthState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    final subscription = ref
        .watch(apiClientProvider)
        .sessionEnded
        .listen((_) => state = AuthState.signedOut);
    ref.onDispose(subscription.cancel);
    return ref.watch(tokenStoreProvider).tokens == null
        ? AuthState.guest
        : AuthState.signedIn;
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final verified = await _repository.register(
      name: name,
      email: email,
      password: password,
    );
    state = verified ? AuthState.signedIn : AuthState.registered;
  }

  Future<void> logIn({required String email, required String password}) async {
    await _repository.logIn(email: email, password: password);
    state = AuthState.signedIn;
  }

  Future<void> signInWithTestAccount(SocialAccount account) async {
    await _repository.signInWithTestAccount(account);
    state = AuthState.signedIn;
  }

  /// Always signs out on this phone, even without a connection.
  Future<void> logOut() async {
    try {
      await _repository.logOut();
    } on ApiException {
      // The server ends the session by itself when it expires.
    }
    state = AuthState.loggedOut;
  }

  /// Throws `ApiException` and changes nothing when the server refused.
  Future<void> deleteAccount({
    required Future<void> Function() forgetOnDevice,
  }) async {
    await _repository.deleteAccount();
    try {
      await forgetOnDevice();
    } finally {
      await _repository.forgetSession();
      state = AuthState.loggedOut;
    }
  }
}
